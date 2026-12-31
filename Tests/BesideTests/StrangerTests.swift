// SPDX-License-Identifier: MIT OR Apache-2.0

import Foundation
import Testing

@testable import Beside

/// Everything that is read from outside, with what a stranger could send. The same numbers come in every run, so a
/// failure can be repeated. BEONUX_ROUNDS tries more of them.
struct StrangerTests {
    private struct Numbers: RandomNumberGenerator {
        var last: UInt64
        mutating func next() -> UInt64 {
            last ^= last << 13
            last ^= last >> 7
            last ^= last << 17
            return last
        }
    }
    private let rounds = ProcessInfo.processInfo.environment["BEONUX_ROUNDS"].flatMap(Int.init) ?? 2000

    /// A good text with some bytes changed, left out or doubled.
    private func damaged(_ good: Data, _ numbers: inout Numbers) -> Data {
        var bytes = [UInt8](good)
        for _ in 0..<Int.random(in: 1...6, using: &numbers) where !bytes.isEmpty {
            let place = Int.random(in: 0..<bytes.count, using: &numbers)
            switch Int.random(in: 0...3, using: &numbers) {
            case 0: bytes[place] = UInt8.random(in: 0...255, using: &numbers)
            case 1: bytes.remove(at: place)
            case 2: bytes.removeSubrange(place...)
            default: bytes.insert(contentsOf: bytes[place...].prefix(40), at: place)
            }
        }
        return Data(bytes)
    }

    @Test func noDamagedListOrSignatureStopsTheAppOrIsTaken() throws {
        let trial = try Trial()
        defer { trial.remove() }
        var numbers = Numbers(last: 0xBE0)
        let (list, first, second) = (
            try trial.file("SHA256SUMS"), try trial.file("SHA256SUMS.gpg"), try trial.file("SHA256SUMS.mldsa")
        )
        for round in 0..<rounds {
            let other = damaged(list, &numbers)
            if other != list { #expect(!Trial.seal.fits(other, openPGP: first, quantumSafe: second), "round \(round)") }
            _ = Signature(damaged(first, &numbers))
            // Without the check of the signature, a list still leads to no file outside of its folder.
            let read = Release(list: String(decoding: other, as: UTF8.self))
            #expect(
                read?.files.allSatisfy { !$0.name.contains("/") && $0.digest.count == 64 } ?? true, "round \(round)")
        }
    }

    @Test func noDamagedAnswerAboutTheDiskStopsTheApp() throws {
        let part: [String: Any] = ["DeviceIdentifier": "disk0s2", "DiskUUID": "A", "Content": "Apple_APFS"]
        let good = try PropertyListSerialization.data(
            fromPropertyList: ["AllDisksAndPartitions": [["Partitions": [part, part]]]], format: .xml, options: 0)
        var numbers = Numbers(last: 0xD15C)
        for _ in 0..<rounds {
            let answer = try? PropertyListSerialization.propertyList(from: damaged(good, &numbers), format: nil)
            // Without a record nothing is ours, whatever the answer says.
            #expect(Parts.found(in: answer as? [String: Any] ?? [:], record: []).isEmpty)
        }
    }
}
