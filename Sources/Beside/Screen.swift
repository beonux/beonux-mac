// SPDX-License-Identifier: MIT OR Apache-2.0

/// What the window shows. The software finds out what it can, so each screen has one thing to do.
public enum Screen: Equatable, Sendable {
    /// Beonux can move in, and takes this much.
    case welcome(Space)
    /// It is being fetched, checked and put in place; from 0 to 1.
    case working(Double)
    /// The one step that only the owner of the Mac can do, in a screen of Apple.
    case allow
    /// Beonux starts at the next start.
    case ready
    /// Beonux is here already.
    case here
    /// It cannot go on, for one of these reasons.
    case stopped(Reason)

    public enum Reason: Equatable, Sendable {
        case appleProcessor
        case tooLittle(gigabytes: Int64)
        case battery
        case unknownDisk
    }

    /// The first screen for this Mac.
    public static func first(for mac: Mac) -> Screen {
        guard mac.hasIntel else { return .stopped(.appleProcessor) }
        guard mac.ours.isEmpty else { return .here }
        guard mac.hasPower else { return .stopped(.battery) }
        switch Space.shared(size: mac.size, smallest: mac.smallest) {
        case .success(let space): return .welcome(space)
        case .failure(let little): return .stopped(.tooLittle(gigabytes: little.gigabytes))
        }
    }

    /// The screen after Beonux is in place.
    public static func placed(on mac: Mac) -> Screen { mac.protection == .on ? .allow : .ready }
}
