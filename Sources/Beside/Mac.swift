// SPDX-License-Identifier: MIT OR Apache-2.0

import Foundation

/// What macOS says about this Mac. Everything here is read, and nothing is changed.
public struct Mac: Equatable, Sendable {
    /// Which systems the T2 chip lets start.
    public enum Protection: Equatable, Sendable { case off, on }

    /// The disk with macOS, such as `disk0`, and the partition on it, such as `disk0s2`.
    public let disk: String
    public let partition: String
    public let size: Int64
    /// The least that macOS can live with, as macOS itself says.
    public let smallest: Int64
    public let protection: Protection
    public let hasIntel: Bool
    /// Plugged in, or more than half full.
    public let hasPower: Bool
    /// The partitions of Beonux that are on this disk already, last one first.
    public let ours: [String]

    /// Ask macOS, with programs that every Mac has.
    public static func read(with run: Run, record: Set<String>) throws -> Mac {
        try read(at: "/", with: run, record: record)
    }

    /// The same for the disk that holds `folder`. The tests use a disk that is only a file.
    static func read(at folder: String, with run: Run, record: Set<String>) throws -> Mac {
        let root = try plist(run(["diskutil", "info", "-plist", folder]))
        let stores = root["APFSPhysicalStores"] as? [[String: Any]] ?? []
        guard stores.count == 1, let partition = stores[0]["APFSPhysicalStore"] as? String else {
            throw Trouble.unknownDisk
        }
        let (size, smallest) = try sizes(of: partition, with: run)
        let disk = "disk" + partition.dropFirst(4).prefix(while: \.isNumber)
        let list = try plist(run(["diskutil", "list", "-plist", disk]))
        return Mac(
            disk: disk, partition: partition, size: size, smallest: smallest,
            protection: protection(of: try? run(["nvram", policy])),
            hasIntel: (try? run(["sysctl", "-n", "hw.optional.arm64"]))?.trimmed != "1",
            hasPower: hasPower(try run(["pmset", "-g", "batt"])),
            ours: Parts.found(in: list, record: record)
        )
    }

    /// How large macOS is on this partition, and the least that it needs.
    static func sizes(of partition: String, with run: Run) throws -> (size: Int64, smallest: Int64) {
        let limits = try plist(run(["diskutil", "apfs", "resizeContainer", partition, "limits", "-plist"]))
        guard let size = limits["CurrentSize"] as? Int64, let smallest = limits["MinimumSizePreferred"] as? Int64 else {
            throw Trouble.unknownDisk
        }
        return (size, smallest)
    }

    /// The name under which the T2 chip's choice is kept.
    static let policy = "94b73556-2197-4702-82a8-3e1337dafbfb:AppleSecureBootPolicy"

    /// `%00` stands for No Security. Anything else, and no answer, means that the person has to allow it.
    static func protection(of answer: String?) -> Protection {
        answer?.trimmed.hasSuffix("%00") == true ? .off : .on
    }

    static func hasPower(_ battery: String) -> Bool {
        guard battery.contains("Battery Power"), let sign = battery.firstIndex(of: "%") else { return true }
        let digits = battery[..<sign].reversed().prefix(while: \.isNumber)
        return Int(String(digits.reversed())).map { $0 >= 50 } ?? false
    }
}

/// Runs a program, with its name first, and returns what it wrote.
public typealias Run = @Sendable ([String]) throws -> String

/// What can go wrong, in the few kinds that a person is told about.
public enum Trouble: Error, Equatable, Sendable {
    case unknownDisk
    case failed(String)
    /// Beonux could not be reached. Trying again goes on where it stopped.
    case offline
    /// What arrived is not what Beonux signed.
    case untrue
}

func plist(_ text: String) throws -> [String: Any] {
    let read = try? PropertyListSerialization.propertyList(from: Data(text.utf8), format: nil)
    guard let words = read as? [String: Any] else { throw Trouble.unknownDisk }
    return words
}

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
