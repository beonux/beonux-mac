// SPDX-License-Identifier: MIT OR Apache-2.0

import Testing

@testable import Beside

struct ScreenTests {
    private let space = Space(before: 500 * Space.gigabyte, macOS: 436 * Space.gigabyte)

    private func mac(
        smallest: Int64 = 200, protection: Mac.Protection = .on, intel: Bool = true, power: Bool = true,
        ours: [String] = []
    ) -> Mac {
        Mac(
            disk: "disk0", partition: "disk0s2", size: 500 * Space.gigabyte, smallest: smallest * Space.gigabyte,
            protection: protection, hasIntel: intel, hasPower: power, ours: ours)
    }

    @Test func eachMacBeginsWithTheScreenThatFitsIt() {
        #expect(Screen.first(for: mac()) == .welcome(Space(before: 500 * Space.gigabyte, macOS: 372 * Space.gigabyte)))
        #expect(Screen.first(for: mac(intel: false)) == .stopped(.appleProcessor))
        #expect(Screen.first(for: mac(power: false)) == .stopped(.battery))
        #expect(Screen.first(for: mac(smallest: 440)) == .stopped(.tooLittle(gigabytes: 2)))
        #expect(Screen.first(for: mac(power: false, ours: ["disk0s3"])) == .here)
    }

    @Test func aMacThatAllowsOtherSystemsIsNotSentToRecovery() {
        #expect(Screen.placed(on: mac(protection: .on)) == .allow)
        #expect(Screen.placed(on: mac(protection: .off)) == .ready)
    }

    private var all: [Screen] {
        [
            .welcome(space), .working(0.5), .allow, .ready, .here, .stopped(.appleProcessor),
            .stopped(.tooLittle(gigabytes: 7)),
            .stopped(.battery), .stopped(.unknownDisk),
        ]
    }

    @Test func bothLanguagesOfferTheSameThings() {
        for screen in all {
            let english = Words(for: screen, french: false)
            let french = Words(for: screen, french: true)
            #expect(english != french)
            #expect((english.button == nil) == (french.button == nil))
            #expect((english.other == nil) == (french.other == nil))
            #expect((english.note == nil) == (french.note == nil))
            #expect(english.steps.count == french.steps.count)
        }
    }

    @Test func noWordOfTheMachineReachesAPerson() {
        for screen in all {
            for french in [false, true] {
                let words = Words(for: screen, french: french)
                let said = ([words.title, words.text, words.button, words.other, words.note] + words.steps).compactMap {
                    $0
                }
                for bad in ["partition", "disk0", "EFI", "APFS", "Terminal", "error", "erreur", "—"] {
                    #expect(!said.joined(separator: " ").contains(bad), "\(bad) in \(words.title)")
                }
            }
        }
    }

    @Test func whatIsLostIsSaidBeforeItHappens() {
        #expect(Words(for: .welcome(space), french: false).note?.contains("64 GB") == true)
        #expect(Words(for: .here, french: false).note?.contains("erases everything saved in Beonux") == true)
        #expect(Words(for: .allow, french: false).note?.contains("lowers a protection") == true)
    }
}
