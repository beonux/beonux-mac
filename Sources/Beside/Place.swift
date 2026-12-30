// SPDX-License-Identifier: MIT OR Apache-2.0

import Foundation

/// Puts Beonux beside macOS, and takes it away again.
///
/// macOS's own `diskutil` makes every change to the disk. Each step leaves a disk that starts macOS, so the
/// Mac may lose its power at any point. The number of each partition is written down as soon as the partition
/// is there, and only what is written down is ever removed.
public struct Place {
    let run: Run
    /// The file with the numbers of the partitions that are ours. It lies in macOS.
    let record: URL

    public init(run: @escaping Run, record: URL) {
        self.run = run
        self.record = record
    }

    /// The numbers that were written down. None if there is no such file.
    public var numbers: Set<String> {
        guard let text = try? String(contentsOf: record, encoding: .utf8) else { return [] }
        return Set(text.split(separator: "\n").map(String.init))
    }

    /// Make room, then one partition after the other. Returns the device of each part by its name.
    public func add(to mac: Mac, space: Space) throws -> [String: String] {
        guard mac.ours.isEmpty, space.before == mac.size else { throw Trouble.failed("the disk has changed") }
        var last = try make(on: mac.disk) {
            ["diskutil", "apfs", "resizeContainer", mac.partition, "\(space.macOS)b",
             "FAT32", Parts.label, "\(1024 * Parts.mebibyte)b", "free", "free", "0"]
        }
        var devices = ["start": last]
        for part in Parts.all {
            let behind = last
            last = try make(on: mac.disk) {
                ["diskutil", "addPartition", behind, "%\(part.kind)%", "%noformat%", "\(part.asked)b"]
            }
            devices[part.name] = last
        }
        return devices
    }

    /// Take away what is ours, last one first, and give macOS all of the space back.
    public func remove(from mac: Mac) throws {
        for device in mac.ours {
            _ = try run(["diskutil", "eraseVolume", "free", "free", device])
        }
        _ = try run(["diskutil", "apfs", "resizeContainer", mac.partition, "0"])
        try? FileManager.default.removeItem(at: record)
    }

    private func list(_ disk: String) throws -> [String: Any] {
        try plist(run(["diskutil", "list", "-plist", disk]))
    }

    /// Run a command that makes one partition, and write the number of the new one down.
    private func make(on disk: String, _ command: () -> [String]) throws -> String {
        let before = Listed.all(in: try list(disk))
        _ = try run(command())
        let new = try Parts.added(before: before, after: try list(disk))
        try FileManager.default.createDirectory(at: record.deletingLastPathComponent(), withIntermediateDirectories: true)
        try numbers.union([new.number]).sorted().joined(separator: "\n").write(to: record, atomically: true, encoding: .utf8)
        return new.device
    }
}

/// Run a program of macOS. Its words go to it one by one, never through a shell.
public func runProgram(_ words: [String]) throws -> String {
    let process = Process(), output = Pipe(), errors = Pipe()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
    process.arguments = words
    process.environment = ["PATH": "/usr/sbin:/usr/bin:/sbin:/bin", "LC_ALL": "C"]
    process.standardOutput = output
    process.standardError = errors
    process.standardInput = FileHandle.nullDevice
    try process.run()
    let text = output.fileHandleForReading.readDataToEndOfFile()
    let wrong = errors.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    guard process.terminationStatus == 0 else {
        let said = String(decoding: wrong.isEmpty ? text : wrong, as: UTF8.self).trimmed
        throw Trouble.failed(said)
    }
    return String(decoding: text, as: UTF8.self)
}
