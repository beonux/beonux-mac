// SPDX-License-Identifier: MIT OR Apache-2.0

import Foundation
import Testing

@testable import Beside

/// Only `make bench` runs this, with the number of MiB in BEONUX_BENCH.
private let mebibytes = ProcessInfo.processInfo.environment["BEONUX_BENCH"].flatMap(Int.init)

@Suite(.enabled(if: mebibytes != nil)) struct BenchTests {
    @Test func theTwoLongStepsAreMeasured() throws {
        let size = try #require(mebibytes) << 20
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(
            "bench-\(UInt32.random(in: 0...UInt32.max))")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let plain = folder.appendingPathComponent("part")
        let target = folder.appendingPathComponent("disk")
        // Half of it can be packed, as in a system. Bytes from a counter are the same in every run.
        var number: UInt64 = 1
        let half = (0..<size / 16).map { _ in
            number &*= 6_364_136_223_846_793_005
            number &+= 1
            return number
        }
        try (half.withUnsafeBytes { Data($0) } + Data(count: size / 2)).write(to: plain)
        try Data(count: size).write(to: target)
        _ = try runProgram(["gzip", "-1", plain.path])
        let packed = folder.appendingPathComponent("part.gz")
        let clock = ContinuousClock()
        let check = try clock.measure { _ = try digest(of: packed) }
        let write = try clock.measure { try Write.unpack(packed, to: target.path, size: Int64(size)) }
        for (name, time) in [("check the fingerprint", check), ("unpack, write and read back", write)] {
            print("\(name): \(Int(Double(size >> 20) / (time / .seconds(1)))) MiB of Beonux each second")
        }
    }
}
