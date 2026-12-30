// SPDX-License-Identifier: MIT OR Apache-2.0

/// How much of the disk Beonux takes. The person is shown the answer, not asked for it.
///
/// Numbers are bytes. A gigabyte is 1,000,000,000 bytes, as macOS counts.
public struct Space: Equatable, Sendable {
    public static let gigabyte: Int64 = 1_000_000_000
    /// Two versions of the system, the start files, and room for a person's own files.
    public static let least = 32 * gigabyte
    /// More than this is of no use for getting to know a system.
    public static let most = 128 * gigabyte
    /// What macOS keeps free, so that it can still update itself.
    public static let keptFree = 30 * gigabyte

    /// What macOS has now, and after the change.
    public let before: Int64
    public let macOS: Int64
    public var beonux: Int64 { before - macOS }

    public init(before: Int64, macOS: Int64) {
        self.before = before
        self.macOS = macOS
    }

    /// Half of what can be spared, in whole gigabytes, between the least and the most.
    /// Says how many bytes are missing if it does not fit.
    public static func shared(size: Int64, smallest: Int64) -> Result<Space, TooLittle> {
        let spare = size - smallest - keptFree
        guard spare >= least else { return .failure(TooLittle(missing: least - spare)) }
        let half = min(max(spare / 2, least), most)
        return .success(Space(before: size, macOS: size - half / gigabyte * gigabyte))
    }
}

/// The disk is too full, by this many bytes.
public struct TooLittle: Error, Equatable, Sendable {
    public let missing: Int64
    /// In whole gigabytes, rounded up: freeing this much is enough.
    public var gigabytes: Int64 { (missing + Space.gigabyte - 1) / Space.gigabyte }
}
