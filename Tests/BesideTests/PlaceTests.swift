// SPDX-License-Identifier: MIT OR Apache-2.0

import Foundation
import Testing

@testable import Beside

/// Whoever has it may change a disk. On a Mac with Intel, two `diskutil` that each resized a trial disk waited for each
/// other for ever. The app never has two.
final class Turn {
    private static let free = DispatchSemaphore(value: 1)
    init() { Self.free.wait() }
    deinit { Self.free.signal() }
}

/// What happened, in its order, from more than one thread.
final class Record: @unchecked Sendable {
    private let lock = NSLock()
    private var all: [String] = []
    var words: [String] { lock.withLock { all } }
    func add(_ word: String) { lock.withLock { all.append(word) } }
}

/// A disk that is only a file, divided like that of a Mac. No real disk is touched.
final class FileDisk {
    let folder: URL
    let name = "Trial\(UInt32.random(in: 0...UInt32.max))"
    var volume: String { "/Volumes/\(name)" }
    private let disk: String
    private let turn = Turn()

    init(gigabytes: Int) throws {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent(name)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appendingPathComponent("mac.sparseimage").path
        _ = try runProgram(["hdiutil", "create", "-quiet", "-size", "\(gigabytes)g", "-type", "SPARSE",
                            "-layout", "GPTSPUD", "-fs", "APFS", "-volname", name, file])
        let said = try runProgram(["hdiutil", "attach", "-nobrowse", file])
        let line = said.split(separator: "\n").first { $0.contains("GUID_partition_scheme") }
        disk = String(try #require(line).prefix(while: { !$0.isWhitespace }))
        // Everything below divides this disk, so it has to be the file and nothing else.
        let facts = try plist(runProgram(["diskutil", "info", "-plist", disk]))
        try #require(facts["BusProtocol"] as? String == "Disk Image", "\(disk) is not a disk image")
    }

    deinit {
        _ = try? runProgram(["hdiutil", "detach", "-force", disk])
        try? FileManager.default.removeItem(at: folder)
    }
}

@Suite(.serialized) struct PlaceTests {
    @Test func theNextTrialDiskWaitsForTheOneBefore() throws {
        let order = Record()
        var first: Turn? = Turn()
        let second = Thread { _ = Turn(); order.add("second") }
        second.start()
        Thread.sleep(forTimeInterval: 0.2)
        order.add("first")
        first = nil
        while !second.isFinished { Thread.sleep(forTimeInterval: 0.01) }
        #expect(first == nil && order.words == ["first", "second"])
    }

    @Test func beonuxMovesInAndOutAndTheFilesOfMacOSStay() throws {
        let disk = try FileDisk(gigabytes: 200)
        let letter = URL(fileURLWithPath: disk.volume).appendingPathComponent("letter.txt")
        try "still here".write(to: letter, atomically: true, encoding: .utf8)
        let place = Place(run: runProgram, record: disk.folder.appendingPathComponent("record"))
        let before = try Mac.read(at: disk.volume, with: runProgram, record: place.numbers)
        let space = try Space.shared(size: before.size, smallest: before.smallest).get()

        let devices = try place.add(to: before, space: space)
        let during = try Mac.read(at: disk.volume, with: runProgram, record: place.numbers)
        #expect(Set(devices.keys) == ["start", "usr", "usr-verity", "usr-verity-sig"])
        #expect(Set(devices.values).isSubset(of: during.ours))
        #expect(abs(during.size - space.macOS) < Parts.mebibyte)
        for part in Parts.all {
            let facts = try plist(runProgram(["diskutil", "info", "-plist", #require(devices[part.name])]))
            #expect(facts["Content"] as? String == part.kind)
            #expect(facts["Size"] as? Int64 ?? 0 >= part.size, "\(part.name) is too small")
        }
        #expect(throws: Trouble.self) { try place.add(to: during, space: space) }

        try place.remove(from: during)
        let after = try Mac.read(at: disk.volume, with: runProgram, record: place.numbers)
        // Not the whole Mac: the least that macOS needs is an estimate of its own, and differs from look to look.
        #expect(after.size == before.size)
        #expect(after.ours.isEmpty)
        #expect(try String(contentsOf: letter, encoding: .utf8) == "still here")
    }

    /// The power can go, or a person can stop the work, behind every single step.
    @Test(arguments: 1...3) func whatWasBegunCanAlwaysBeRemoved(steps: Int) throws {
        let mac = MadeUpDisk(steps: steps)
        let record = FileManager.default.temporaryDirectory.appendingPathComponent("record-\(steps)-\(UInt32.random(in: 0...UInt32.max))")
        let place = Place(run: mac.run, record: record)
        let before = try Mac.read(with: mac.run, record: place.numbers)
        let space = try Space.shared(size: before.size, smallest: before.smallest).get()
        #expect(throws: Trouble.failed("the power is gone")) { try place.add(to: before, space: space) }

        mac.powerIsBack()
        let found = try Mac.read(with: mac.run, record: place.numbers)
        #expect(found.ours.count == steps)
        try place.remove(from: found)
        #expect(try Mac.read(with: mac.run, record: place.numbers) == before)
        #expect(mac.theirs == ["disk0s1", "disk0s2"])
    }

    /// `diskutil` said on a Mac with Intel that it had resized, and the size was the old one.
    @Test(arguments: [2, 5]) func theSpaceIsAskedForAgainUntilMacOSHasIt(refusals: Int) throws {
        let mac = MadeUpDisk(steps: .max)
        mac.refusals = refusals
        let record = FileManager.default.temporaryDirectory.appendingPathComponent("record-\(UInt32.random(in: 0...UInt32.max))")
        defer { try? FileManager.default.removeItem(at: record) }
        let place = Place(run: mac.run, record: record, pause: { _ in })
        let before = try Mac.read(with: mac.run, record: place.numbers)
        _ = try place.add(to: before, space: Space.shared(size: before.size, smallest: before.smallest).get())
        let during = try Mac.read(with: mac.run, record: place.numbers)
        guard refusals < 5 else {
            #expect(throws: Trouble.failed("macOS did not take the free space back. Restart the Mac and try again.")) {
                try place.remove(from: during)
            }
            #expect(!place.numbers.isEmpty)
            return
        }
        try place.remove(from: during)
        #expect(try Mac.read(with: mac.run, record: place.numbers) == before)
    }

    @Test func aPauseLastsAsLongAsItSays() {
        let place = Place(run: { _ in "" }, record: FileManager.default.temporaryDirectory)
        #expect(ContinuousClock().measure { place.pause(1) } >= .milliseconds(900))
    }

    @Test func aProgramThatFailsSaysWhy() {
        #expect(throws: Trouble.failed("no such thing")) { try runProgram(["sh", "-c", "echo no such thing >&2; exit 3"]) }
        #expect(throws: Trouble.failed("said here")) { try runProgram(["sh", "-c", "echo said here; exit 3"]) }
    }
}

/// Behaves like `diskutil` on a disk that exists only here, and stops after a number of steps.
final class MadeUpDisk: @unchecked Sendable {
    private let whole = 500 * Space.gigabyte
    private var parts = [part("disk0s1", "EFI", "EFI"), part("disk0s2", "MACOS")]
    private var size = 500 * Space.gigabyte
    private var left: Int
    /// How often it says that macOS has the space, and it has not.
    var refusals = 0
    private var count = 2

    init(steps: Int) { left = steps }

    var theirs: [String] { parts.compactMap { $0["DeviceIdentifier"] as? String } }
    var run: Run { { try self.answer($0) } }
    func powerIsBack() { left = .max }

    private func answer(_ words: [String]) throws -> String {
        switch words.dropFirst().first {
        case "addPartition": try add(words[3].trimmingCharacters(in: ["%"]))
        case "eraseVolume": parts.removeAll { $0["DeviceIdentifier"] as? String == words[4] }
        case "apfs" where words[4] == "0" && refusals > 0: refusals -= 1
        case "apfs" where words[4] == "0": size = whole
        case "apfs" where words[4] != "limits":
            try add("Microsoft Basic Data")
            size = Int64(words[4].dropLast()) ?? 0
        default: return try facts(words)
        }
        return ""
    }

    private func facts(_ words: [String]) throws -> String {
        var known = try aMac(partitions: parts)
        known["diskutil apfs resizeContainer disk0s2 limits -plist"] =
            try xml(["CurrentSize": size, "MinimumSizePreferred": 200 * Space.gigabyte])
        return try answers(known)(words)
    }

    private func add(_ kind: String) throws {
        guard left > 0 else { throw Trouble.failed("the power is gone") }
        left -= 1
        count += 1
        parts.append(part("disk0s\(count)", "NEW\(count)", kind))
    }
}
