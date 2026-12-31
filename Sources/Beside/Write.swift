// SPDX-License-Identifier: MIT OR Apache-2.0

import CryptoKit
import Foundation

/// Unpacks the parts of Beonux onto the partitions that `Place` made, and reads them back.
public enum Write {
    /// How much is held in memory at a time. A disk takes whole blocks only, and this is many of them.
    static let piece = 4 * Int(Parts.mebibyte)

    /// `devices` is what `Place.add` returned. `progress` goes from 0 to 1.
    public static func all(
        _ files: Fetch.Checked, to devices: [String: String], parts: [Parts.Part] = Parts.all,
        progress: (Double) -> Void
    ) throws {
        let whole = Double(parts.reduce(0) { $0 + $1.size })
        var done = 0.0
        for part in parts {
            guard let device = devices[part.name], let file = files.parts[part.name] else { throw Trouble.unknownDisk }
            // The raw device leaves out a cache that would hold gigabytes.
            try unpack(file, to: "/dev/r\(device)", size: part.size)
            done += Double(part.size)
            progress(done / whole)
        }
    }

    /// Fill `size` bytes: what is in the file, then zeros, so that nothing of an earlier owner remains there.
    static func unpack(_ file: URL, to target: String, size: Int64) throws {
        let gzip = Process()
        let pipe = Pipe()
        gzip.executableURL = URL(fileURLWithPath: "/usr/bin/gzip")
        gzip.arguments = ["-dc", file.path]
        gzip.standardOutput = pipe
        gzip.standardError = FileHandle.nullDevice
        let disk = try FileHandle(forUpdating: URL(fileURLWithPath: target))
        try gzip.run()
        let source = pipe.fileHandleForReading
        var written = SHA256()
        var left = size
        while left > 0 {
            let want = min(piece, Int(left))
            var block = try filled(from: source, want)
            block.append(Data(count: want - block.count))
            try disk.write(contentsOf: block)
            written.update(data: block)
            left -= Int64(want)
        }
        let more = try source.read(upToCount: 1) ?? Data()
        try source.close()
        gzip.waitUntilExit()
        guard more.isEmpty, gzip.terminationStatus == 0 else { throw Trouble.failed("the file does not fit") }
        try disk.synchronize()
        try disk.seek(toOffset: 0)
        guard try read(disk, size: size) == written.finalize() else {
            throw Trouble.failed("the disk returns something else")
        }
    }

    /// A pipe gives what it has. This waits until there is enough, or no more.
    private static func filled(from source: FileHandle, _ count: Int) throws -> Data {
        var data = Data()
        while data.count < count, let more = try source.read(upToCount: count - data.count), !more.isEmpty {
            data.append(more)
        }
        return data
    }

    private static func read(_ disk: FileHandle, size: Int64) throws -> SHA256.Digest {
        var hash = SHA256()
        var left = size
        while left > 0 {
            let block = try filled(from: disk, min(piece, Int(left)))
            guard !block.isEmpty else { break }
            hash.update(data: block)
            left -= Int64(block.count)
        }
        return hash.finalize()
    }
}
