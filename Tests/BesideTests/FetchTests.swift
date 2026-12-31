// SPDX-License-Identifier: MIT OR Apache-2.0

import CryptoKit
import Foundation
import Testing

@testable import Beside

/// A small release that was signed with keys made for this test and thrown away.
struct Trial {
    let server: URL
    let folder: URL
    private let base: URL
    static let signed = Bundle.module.url(forResource: "Release", withExtension: nil)!
    static let seal = Seal(
        first: Data(base64Encoded: "1Xfz1kvCqr5aVfDen/ixQ9pSfqt2m7zjcQQ2HM2NwK8=")!,
        second: (try? String(contentsOf: signed.appendingPathComponent("trial-key.pem"), encoding: .utf8)) ?? "")
    static let usr = "beonux-v3_0.0.1.usr.0a1b.raw.gz"

    init() throws {
        base = FileManager.default.temporaryDirectory.appendingPathComponent(
            "fetch-\(UInt32.random(in: 0...UInt32.max))")
        (server, folder) = (base.appendingPathComponent("server"), base.appendingPathComponent("mac"))
        try FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        try FileManager.default.copyItem(at: Trial.signed, to: server)
    }

    func fetch(run: @escaping Run = runProgram) -> Fetch {
        Fetch(run: run, folder: folder, address: server.absoluteString, seal: Trial.seal)
    }
    func file(_ name: String) throws -> Data { try Data(contentsOf: Trial.signed.appendingPathComponent(name)) }
    func remove() { try? FileManager.default.removeItem(at: base) }
}

@Suite(.serialized) struct FetchTests {
    @Test func aSignedReleaseArrivesWhole() throws {
        let trial = try Trial()
        defer { trial.remove() }
        let files = try trial.fetch().all()
        #expect(files.version == "0.0.1")
        #expect(try Data(contentsOf: files.start) == Data("start".utf8))
        #expect(Set(files.parts.keys) == Set(Parts.all.map(\.name)))
        try trial.fetch().forget()
        #expect(!FileManager.default.fileExists(atPath: trial.folder.path))
    }

    /// The lid was closed in the middle of the large file.
    @Test func aFetchThatStoppedGoesOnFromTheLastByte() throws {
        let trial = try Trial()
        defer { trial.remove() }
        try FileManager.default.createDirectory(at: trial.folder, withIntermediateDirectories: true)
        let part = trial.folder.appendingPathComponent(Trial.usr)
        try trial.file(Trial.usr).prefix(100).write(to: part)
        // The server has lost those 100 bytes, so a fetch from the beginning would end with a wrong file.
        let broken = Data(count: 100) + (try trial.file(Trial.usr)).dropFirst(100)
        try broken.write(to: trial.server.appendingPathComponent(Trial.usr))
        _ = try trial.fetch().all()
        #expect(try Data(contentsOf: part) == trial.file(Trial.usr))
    }

    @Test func aSecondRunFetchesOnlyTheList() throws {
        let trial = try Trial()
        defer { trial.remove() }
        _ = try trial.fetch().all()
        for name in try FileManager.default.contentsOfDirectory(atPath: trial.server.path)
        where name.hasPrefix("beonux-v3") {
            try FileManager.default.removeItem(at: trial.server.appendingPathComponent(name))
        }
        #expect(try trial.fetch().all().version == "0.0.1")
    }

    @Test func aDamagedPartIsFetchedOnceMoreFromTheBeginning() throws {
        let trial = try Trial()
        defer { trial.remove() }
        try FileManager.default.createDirectory(at: trial.folder, withIntermediateDirectories: true)
        try Data(count: 100).write(to: trial.folder.appendingPathComponent(Trial.usr))
        try Data("old".utf8).write(to: trial.folder.appendingPathComponent("beonux-v3_0.0.0.efi"))
        _ = try trial.fetch().all()
        #expect(
            try digest(of: trial.folder.appendingPathComponent(Trial.usr))
                == digest(of: Trial.signed.appendingPathComponent(Trial.usr)))
        #expect(
            try FileManager.default.contentsOfDirectory(atPath: trial.folder.path).count == 4,
            "an old version stays behind")
    }

    @Test func aFileThatWasExchangedIsRefused() throws {
        let trial = try Trial()
        defer { trial.remove() }
        try Data("other".utf8).write(to: trial.server.appendingPathComponent("beonux-v3_0.0.1.efi"))
        #expect(throws: Trouble.untrue) { try trial.fetch().all() }
    }

    @Test func aListThatWasChangedIsRefusedBeforeAnythingElseIsFetched() throws {
        let trial = try Trial()
        defer { trial.remove() }
        try (trial.file("SHA256SUMS") + Data("\n".utf8)).write(to: trial.server.appendingPathComponent("SHA256SUMS"))
        #expect(throws: Trouble.untrue) { try trial.fetch().all() }
        #expect(!FileManager.default.fileExists(atPath: trial.folder.appendingPathComponent(Trial.usr).path))
    }

    @Test func aMacWithoutANetworkSaysOffline() throws {
        let trial = try Trial()
        defer { trial.remove() }
        #expect(throws: Trouble.offline) { try trial.fetch(run: { _ in throw Trouble.failed("no route") }).all() }
    }

    @Test func theAppAsksTheReleasePageOfBeonux() {
        let fetch = Fetch(run: runProgram, folder: URL(fileURLWithPath: "/nowhere"))
        #expect(fetch.address == "https://github.com/beonux/beonux-core/releases/latest/download")
        #expect(fetch.seal.first == Seal.beonux.first)
    }
}

struct SealTests {
    @Test func bothSignaturesAreChecked() throws {
        let trial = try Trial()
        defer { trial.remove() }
        let (list, first, second) = (
            try trial.file("SHA256SUMS"), try trial.file("SHA256SUMS.gpg"), try trial.file("SHA256SUMS.mldsa")
        )
        #expect(Trial.seal.fits(list, openPGP: first, quantumSafe: second))
        #expect(!Seal.beonux.fits(list, openPGP: first, quantumSafe: second), "signed by somebody else")
        if #available(macOS 26.0, *) {
            #expect(!Trial.seal.fits(list, openPGP: first, quantumSafe: Data()))
            #expect(!Seal(first: Trial.seal.first, second: "no key").fits(list, openPGP: first, quantumSafe: second))
        }
    }

    /// Whatever a stranger sends, it is refused and nothing stops working.
    @Test func noChangedSignatureIsAccepted() throws {
        let trial = try Trial()
        defer { trial.remove() }
        // The other signature is right, so only the changed one can be the reason.
        let (list, first, second) = (
            try trial.file("SHA256SUMS"), try trial.file("SHA256SUMS.gpg"), try trial.file("SHA256SUMS.mldsa")
        )
        #expect(Trial.seal.fits(list, openPGP: first, quantumSafe: second))
        // The two bytes in front of the numbers are only a hint for speed, and what is not signed may differ.
        for length in 0..<first.count { #expect(Signature(first.prefix(length)) == nil, "\(length) bytes") }
        #expect(Signature(first + Data([0])) == nil)
        for place in [0, 2, 3, 4, 5, 10, 60, first.count - 1, first.count - 40] {
            var changed = first
            changed[place] ^= 1
            #expect(!Trial.seal.fits(list, openPGP: changed, quantumSafe: second), "byte \(place)")
        }
    }

    /// People compare this number. OpenPGP makes it with SHA-1 from the key and the second in which it was made.
    @Test func theKeyInTheAppHasThePublishedFingerprint() {
        let body =
            Data([4, 0x6B, 0x34, 0xCB, 0x63, 22, 9, 0x2B, 6, 1, 4, 1, 0xDA, 0x47, 0x0F, 1, 1, 7, 0x40])
            + Seal.beonux.first
        let number = Insecure.SHA1.hash(data: Data([0x99, 0, UInt8(body.count)]) + body).hex
        #expect(number == "e6a8c8fdebd4a081c22c58f96ba711af81e156ae")
    }

    @available(macOS 26.0, *)
    @Test func theSecondKeyInTheAppCanBeUsed() throws {
        let lines = Seal.beonux.second.split(separator: "\n").filter { !$0.hasPrefix("-") }.joined()
        let key = try #require(Data(base64Encoded: lines))
        #expect(throws: Never.self) { try MLDSA87.PublicKey(rawRepresentation: key.dropFirst(22)) }
    }

    @Test func aNumberOfTheSignatureMayBeShort() {
        var short = Reader(Data([0, 9, 1, 2]))
        var long = Reader(Data([1, 1] + [UInt8](repeating: 1, count: 40)))
        #expect(short.long() == Data(count: 30) + Data([1, 2]))
        #expect(long.long() == nil, "257 bits")
    }
}

struct ReleaseTests {
    private let digest = String(repeating: "a", count: 64)
    private func list(_ names: [String]) -> String { names.map { "\(digest)  \($0)" }.joined(separator: "\n") }
    private let whole = ["x.efi", "x.usr.1.raw.gz", "x.usr-verity.2.raw.gz", "x.usr-verity-sig.3.raw.gz"]
        .map { $0.replacingOccurrences(of: "x.", with: "beonux-v3_0.0.2.") }

    @Test func onlyTheFilesOfAnIntelMacAreTaken() throws {
        let release = try #require(Release(list: list(whole + ["beonux-znver4_0.0.2.efi", "beonux-v3_0.0.2.raw.zst"])))
        #expect(release.version == "0.0.2")
        #expect(release.files.map(\.name).sorted() == whole.sorted())
    }

    @Test func aListThatIsNotClearIsRefused() {
        #expect(Release(list: "") == nil)
        #expect(Release(list: list(Array(whole.dropLast()))) == nil, "a part is missing")
        #expect(Release(list: list(whole + ["beonux-v3_0.0.3.efi"])) == nil, "two versions")
        #expect(Release(list: list(whole.map { "../\($0)" })) == nil, "a path out of the folder")
    }
}

@Suite(.serialized) struct WriteTests {
    private func file(_ text: Data, _ work: (URL) throws -> Void) throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(
            "write-\(UInt32.random(in: 0...UInt32.max))")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let plain = folder.appendingPathComponent("part")
        try text.write(to: plain)
        _ = try runProgram(["gzip", plain.path])
        try work(folder.appendingPathComponent("part.gz"))
    }

    @Test func whatWasThereBeforeIsGoneBehindTheNewPart() throws {
        try file(Data("new".utf8)) { packed in
            let target = packed.deletingLastPathComponent().appendingPathComponent("disk")
            try Data(repeating: 7, count: 2000).write(to: target)
            try Write.unpack(packed, to: target.path, size: 1024)
            #expect(
                try Data(contentsOf: target) == Data("new".utf8) + Data(count: 1021) + Data(repeating: 7, count: 976))
        }
    }

    @Test func aPartThatIsTooLargeOrBrokenIsAnError() throws {
        try file(Data(count: 2000)) { packed in
            let target = packed.deletingLastPathComponent().appendingPathComponent("disk")
            try Data(count: 4000).write(to: target)
            #expect(throws: Trouble.failed("the file does not fit")) {
                try Write.unpack(packed, to: target.path, size: 1000)
            }
            try Data("no gzip".utf8).write(to: packed)
            #expect(throws: Trouble.failed("the file does not fit")) {
                try Write.unpack(packed, to: target.path, size: 1000)
            }
        }
    }

    @Test func aDiskThatForgetsIsFound() throws {
        try file(Data("new".utf8)) { packed in
            #expect(throws: (any Error).self) { try Write.unpack(packed, to: "/dev/null", size: 1024) }
        }
    }

    /// From the signed files to the partitions, on a disk that is only a file.
    @Test func aFetchedReleaseReachesThePartitionsOfATrialDisk() throws {
        let trial = try Trial()
        let disk = try FileDisk(gigabytes: 200)
        defer { trial.remove() }
        let files = try trial.fetch().all()
        let place = Place(run: runProgram, record: disk.folder.appendingPathComponent("record"))
        let mac = try Mac.read(at: disk.volume, with: runProgram, record: place.numbers)
        let devices = try place.add(to: mac, space: Space.shared(size: mac.size, smallest: mac.smallest).get())
        // Writing and reading back 4 GB takes many minutes on a slow Mac, so only `make full` fills the largest part.
        let full = ProcessInfo.processInfo.environment["BEONUX_FULL"] != nil
        let parts = Parts.all.map {
            Parts.Part(name: $0.name, kind: $0.kind, size: full ? $0.size : min($0.size, 64 * Parts.mebibyte))
        }
        var last = 0.0
        try Write.all(files, to: devices, parts: parts) { last = $0 }
        #expect(last == 1)
        let device = try #require(devices["usr"])
        let start = try FileHandle(forReadingFrom: URL(fileURLWithPath: "/dev/r\(device)")).read(upToCount: 4096)
        #expect(start == Data(repeating: UInt8(ascii: "u"), count: 4096))
        #expect(throws: Trouble.unknownDisk) { try Write.all(files, to: [:]) { _ in } }
    }
}
