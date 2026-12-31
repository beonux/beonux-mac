// SPDX-License-Identifier: MIT OR Apache-2.0

/// The partitions that Beonux needs, and which ones on a disk are its own.
public enum Parts {
    /// One partition: its kind, as the standard for partition tables numbers it, and its size in bytes.
    public struct Part: Equatable, Sendable {
        public let name: String
        public let kind: String
        public let size: Int64
        /// What `diskutil` has to be asked for: from a large partition it takes 128 MiB for one of Apple's own.
        var asked: Int64 { size >= 1024 * mebibyte ? size + 128 * mebibyte : size }
    }

    static let mebibyte: Int64 = 1_048_576
    /// The partition with the start files. The Mac's start chooser shows this name.
    static let label = "BEONUX"

    /// The hashes, their signature and the system. Beonux makes the rest itself at its first start.
    public static let all = [
        Part(name: "usr-verity", kind: "77FF5F63-E7B6-4633-ACF4-1565B864C0E6", size: 40 * mebibyte),
        Part(name: "usr-verity-sig", kind: "E7BB33FB-06CF-4E81-8273-E543B413E2E2", size: mebibyte),
        Part(name: "usr", kind: "8484680C-9521-48C6-9C11-B0720656F69E", size: 4096 * mebibyte),
    ]

    /// Which partitions belong to Beonux, last one first, so that each can go without moving another.
    ///
    /// `record` holds the numbers of the partitions that Beonux made. Their kind is not enough: another Linux
    /// on the same Mac may use the same kinds, and must stay. Apple's tool puts a small partition of its own
    /// behind some of them; it goes with the one before it.
    static func found(in list: [String: Any], record: Set<String>) -> [String] {
        var ours: [String] = []
        var lastWasOurs = false
        for part in Listed.all(in: list) {
            lastWasOurs = record.contains(part.number) || (lastWasOurs && part.isApples)
            if lastWasOurs { ours.append(part.device) }
        }
        return ours.reversed()
    }

    /// The one partition that is in the list and not among `before`, leaving out Apple's own.
    static func added(before: [Listed], after list: [String: Any]) throws -> Listed {
        let fresh = Listed.all(in: list).filter { !before.contains($0) && !$0.isApples }
        guard fresh.count == 1 else { throw Trouble.unknownDisk }
        return fresh[0]
    }
}

/// A partition as `diskutil list` names it.
struct Listed: Equatable {
    let device: String
    let number: String
    let kind: String
    /// Apple's tool puts small ones of this kind behind large partitions.
    var isApples: Bool { kind == "Apple_Boot" }

    static func all(in list: [String: Any]) -> [Listed] {
        let disks = list["AllDisksAndPartitions"] as? [[String: Any]]
        let parts = disks?.first?["Partitions"] as? [[String: Any]]
        return (parts ?? []).compactMap { part in
            guard let device = part["DeviceIdentifier"] as? String, let number = part["DiskUUID"] as? String,
                let kind = part["Content"] as? String
            else { return nil }
            return Listed(device: device, number: number, kind: kind)
        }
    }
}
