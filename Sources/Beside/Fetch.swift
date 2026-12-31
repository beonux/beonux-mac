// SPDX-License-Identifier: MIT OR Apache-2.0

import CryptoKit
import Foundation

/// Fetches Beonux into a folder of macOS, and checks it there. The disk is not changed for this.
public struct Fetch {
    /// Files that are all there and all right. Only `Fetch` makes one, so nothing unchecked reaches the disk.
    public struct Checked: Sendable {
        public let version: String
        let start: URL
        let parts: [String: URL]
    }

    let run: Run
    let folder: URL
    let address: String
    let seal: Seal

    /// `folder` keeps what has arrived, so that the next try goes on from there.
    public init(run: @escaping Run, folder: URL) {
        self.init(
            run: run, folder: folder, address: "https://github.com/beonux/beonux-core/releases/latest/download",
            seal: .beonux)
    }

    init(run: @escaping Run, folder: URL, address: String, seal: Seal) {
        (self.run, self.folder, self.address, self.seal) = (run, folder, address, seal)
    }

    /// Everything that a Mac needs. Fails with `offline`, and can then be asked again, or with `untrue`.
    public func all() throws -> Checked {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let list = try fresh("SHA256SUMS")
        guard seal.fits(list, openPGP: try fresh("SHA256SUMS.gpg"), quantumSafe: try fresh("SHA256SUMS.mldsa")),
            let release = Release(list: String(decoding: list, as: UTF8.self))
        else { throw Trouble.untrue }
        try clean(keeping: Set(release.files.map(\.name)))
        for file in release.files { try fetch(file) }
        return Checked(
            version: release.version, start: place(release.start.name),
            parts: release.parts.mapValues { place($0.name) })
    }

    /// Give the space back once Beonux is on the disk.
    public func forget() throws { try FileManager.default.removeItem(at: folder) }

    private func place(_ name: String) -> URL { folder.appendingPathComponent(name) }

    /// A small file that may have changed since the last time.
    private func fresh(_ name: String) throws -> Data {
        try? FileManager.default.removeItem(at: place(name))
        try get(name)
        return try Data(contentsOf: place(name))
    }

    /// What an earlier version left would only take space.
    private func clean(keeping names: Set<String>) throws {
        for name in try FileManager.default.contentsOfDirectory(atPath: folder.path) where !names.contains(name) {
            try FileManager.default.removeItem(at: place(name))
        }
    }

    /// Go on where it stopped. A file that is wrong at its end is fetched once more from the beginning.
    private func fetch(_ file: Release.File) throws {
        if try digest(of: place(file.name)) == file.digest { return }
        try? get(file.name)
        if try digest(of: place(file.name)) == file.digest { return }
        try? FileManager.default.removeItem(at: place(file.name))
        try get(file.name)
        guard try digest(of: place(file.name)) == file.digest else { throw Trouble.untrue }
    }

    /// macOS's own `curl` goes on from the last byte that has arrived.
    private func get(_ name: String) throws {
        do {
            _ = try run([
                "curl", "--fail", "--location", "--silent", "--show-error", "--retry", "5", "--connect-timeout", "20",
                "--continue-at", "-", "--output", place(name).path, "\(address)/\(name)",
            ])
        } catch { throw Trouble.offline }
    }
}

/// The SHA-256 of a file in lower case, or nil if there is none.
func digest(of file: URL) throws -> String? {
    guard let source = try? FileHandle(forReadingFrom: file) else { return nil }
    var hash = SHA256()
    while let piece = try source.read(upToCount: Write.piece), !piece.isEmpty { hash.update(data: piece) }
    return hash.finalize().hex
}

extension Sequence<UInt8> {
    var hex: String { map { String(format: "%02x", $0) }.joined() }
}
