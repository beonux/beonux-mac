// SPDX-License-Identifier: MIT OR Apache-2.0

import Foundation
import Testing

@testable import Beside

/// Answers like macOS, from what a test wrote down.
func answers(_ known: [String: String]) -> Run {
    { words in
        guard let answer = known[words.joined(separator: " ")] else { throw Trouble.failed("not known: \(words)") }
        return answer
    }
}

func xml(_ words: [String: Any]) throws -> String {
    String(
        decoding: try PropertyListSerialization.data(fromPropertyList: words, format: .xml, options: 0), as: UTF8.self)
}

/// The answers of a Mac with a disk of 500 GB.
func aMac(partitions: [[String: Any]] = [], changed: [String: String] = [:]) throws -> [String: String] {
    let store: [String: Any] = ["APFSPhysicalStores": [["APFSPhysicalStore": "disk0s2"]]]
    let limits: [String: Any] = ["CurrentSize": 500_000_000_000, "MinimumSizePreferred": 200_000_000_000]
    return [
        "diskutil info -plist /": try xml(store),
        "diskutil apfs resizeContainer disk0s2 limits -plist": try xml(limits),
        "diskutil list -plist disk0": try xml(["AllDisksAndPartitions": [["Partitions": partitions]]]),
        "nvram \(Mac.policy)": "\(Mac.policy)\t%00\n",
        "sysctl -n hw.optional.arm64": "0\n",
        "pmset -g batt": "Now drawing from 'AC Power'\n -InternalBattery-0 (id=1)\t9%; charging;",
    ].merging(changed) { $1 }
}

func part(_ device: String, _ number: String, _ kind: String = "Apple_APFS") -> [String: Any] {
    ["DeviceIdentifier": device, "DiskUUID": number, "Content": kind]
}

struct MacTests {
    @Test func aMacIsReadWithoutAQuestionToThePerson() throws {
        let mac = try Mac.read(with: answers(aMac()), record: [])
        #expect(
            mac
                == Mac(
                    disk: "disk0", partition: "disk0s2", size: 500_000_000_000, smallest: 200_000_000_000,
                    protection: .off, hasIntel: true, hasPower: true, ours: []))
    }

    @Test func aDiskWithTwoDigitsKeepsItsName() throws {
        let store: [String: Any] = ["APFSPhysicalStores": [["APFSPhysicalStore": "disk12s2"]]]
        var known = try aMac(changed: ["diskutil info -plist /": xml(store)])
        known["diskutil apfs resizeContainer disk12s2 limits -plist"] =
            known["diskutil apfs resizeContainer disk0s2 limits -plist"]
        known["diskutil list -plist disk12"] = known["diskutil list -plist disk0"]
        #expect(try Mac.read(with: answers(known), record: []).disk == "disk12")
    }

    @Test func onlyAClearYesOfTheChipCountsAsAllowed() {
        #expect(Mac.protection(of: "x\t%00\n") == .off)
        for answer in ["x\t%01\n", "x\t%02", "", nil] {
            #expect(Mac.protection(of: answer) == .on)
        }
    }

    @Test(arguments: [
        ("'AC Power' 3%", true), ("'Battery Power' 50%;", true), ("'Battery Power'\t49%;", false),
        ("'Battery Power' 100%", true), ("'Battery Power' %", false), ("", true),
    ])
    func aMacOnBatteryNeedsHalfOfIt(answer: String, enough: Bool) {
        #expect(Mac.hasPower(answer) == enough)
    }

    @Test func anAppleProcessorIsSeen() throws {
        let mac = try Mac.read(with: answers(aMac(changed: ["sysctl -n hw.optional.arm64": "1\n"])), record: [])
        #expect(!mac.hasIntel)
    }

    @Test(arguments: ["diskutil info -plist /", "diskutil apfs resizeContainer disk0s2 limits -plist"])
    func anUnknownDiskIsLeftAlone(question: String) throws {
        for answer in [try xml(["other": 1]), "no list"] {
            #expect(throws: Trouble.unknownDisk) {
                try Mac.read(with: answers(aMac(changed: [question: answer])), record: [])
            }
        }
    }

    @Test func anotherLinuxOnTheSameMacIsNeverOurs() throws {
        let usr = Parts.all[2].kind
        let parts = [
            part("disk0s1", "A"), part("disk0s2", "B", "Apple_Boot"), part("disk0s3", "OURS", usr),
            part("disk0s4", "C", "Apple_Boot"), part("disk0s5", "THEIRS", usr), part("disk0s6", "D", "Apple_Boot"),
        ]
        let mac = try Mac.read(with: answers(aMac(partitions: parts)), record: ["OURS"])
        #expect(mac.ours == ["disk0s4", "disk0s3"])
    }

    @Test func aPartitionWithoutANumberIsLeftAlone() throws {
        let mac = try Mac.read(with: answers(aMac(partitions: [["DeviceIdentifier": "disk0s1"]])), record: [""])
        #expect(mac.ours.isEmpty)
        #expect(Listed.all(in: [:]).isEmpty)
    }

    @Test func twoNewPartitionsAtOnceStopTheWork() {
        let list: [String: Any] = [
            "AllDisksAndPartitions": [["Partitions": [part("disk0s3", "X"), part("disk0s4", "Y")]]]
        ]
        #expect(throws: Trouble.unknownDisk) { try Parts.added(before: [], after: list) }
        #expect(throws: Trouble.unknownDisk) { try Parts.added(before: Listed.all(in: list), after: list) }
    }
}

struct SpaceTests {
    @Test func beonuxTakesHalfOfWhatMacOSCanSpare() throws {
        let space = try Space.shared(size: 500 * Space.gigabyte, smallest: 370 * Space.gigabyte).get()
        #expect(space.beonux == 50 * Space.gigabyte)
        #expect(space.macOS == 450 * Space.gigabyte)
    }

    /// Every size of a disk from 0 to 2,000 GB, and every use of it, in steps.
    @Test func macOSAlwaysKeepsItsRoom() {
        for size in stride(from: Int64(0), through: 2000, by: 10) {
            for smallest in stride(from: Int64(0), through: size, by: 7) {
                switch Space.shared(size: size * Space.gigabyte, smallest: smallest * Space.gigabyte) {
                case .success(let space):
                    #expect(space.macOS - smallest * Space.gigabyte >= Space.keptFree)
                    #expect((Space.least...Space.most).contains(space.beonux))
                case .failure(let little):
                    let freed = (smallest - little.gigabytes) * Space.gigabyte
                    #expect((try? Space.shared(size: size * Space.gigabyte, smallest: freed).get()) != nil)
                }
            }
        }
    }

    @Test func oneByteTooLittleIsOneGigabyteToFree() {
        #expect(TooLittle(missing: 1).gigabytes == 1)
        #expect(TooLittle(missing: Space.gigabyte).gigabytes == 1)
    }
}
