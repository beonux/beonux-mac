// SPDX-License-Identifier: MIT OR Apache-2.0

import Beside
import SwiftUI

/// One screen of the window: the mark, one sentence, what it means, and one button.
///
/// Every distance is a step of the golden ratio from 13, the size of small text: 8, 13, 21, 34, 55.
public struct MoveIn: View {
    public static let size = CGSize(width: 610, height: 377)
    static let indigo = Color(red: 0x43 / 255, green: 0x49 / 255, blue: 0xC8 / 255)

    let screen: Screen
    let words: Words
    let press: () -> Void
    let pressOther: () -> Void
    @Environment(\.colorScheme) private var scheme

    public init(_ screen: Screen, french: Bool, press: @escaping () -> Void = {}, pressOther: @escaping () -> Void = {})
    {
        self.screen = screen
        words = Words(for: screen, french: french)
        self.press = press
        self.pressOther = pressOther
    }

    private var ground: Color { scheme == .dark ? Color(red: 0.078, green: 0.075, blue: 0.102) : .white }
    private var ink: Color { scheme == .dark ? .white : Color(red: 0.078, green: 0.075, blue: 0.102) }
    /// At least seven to one on the ground, in both themes.
    private var quiet: Color { ink.opacity(scheme == .dark ? 0.76 : 0.74) }

    public var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 21)
            if words.steps.isEmpty { mark.padding(.bottom, 21) }
            Text(words.title).font(Letters.title(34)).foregroundStyle(ink).accessibilityAddTraits(.isHeader)
            Text(words.text).font(Letters.text(17)).foregroundStyle(quiet).padding(.top, 8)
            if !words.steps.isEmpty { steps.padding(.top, 21) }
            action.padding(.top, words.steps.isEmpty ? 34 : 21)
            Spacer(minLength: 13)
            if let note = words.note {
                Text(note).font(Letters.text(13)).foregroundStyle(quiet).padding(.bottom, 21)
            }
        }
        .multilineTextAlignment(.center)
        .padding(.horizontal, 34)
        .frame(width: Self.size.width, height: Self.size.height)
        .background(ground)
    }

    private var mark: some View {
        Image(nsImage: Letters.mark(dark: scheme == .dark)).resizable().scaledToFit().frame(height: 55)
            .accessibilityHidden(true)
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: 13) {
            ForEach(Array(words.steps.enumerated()), id: \.offset) { place, step in
                HStack(alignment: .firstTextBaseline, spacing: 13) {
                    Text("\(place + 1)").font(Letters.title(21)).foregroundStyle(scheme == .dark ? ink : Self.indigo)
                        .frame(width: 13)
                    Text(step).font(Letters.text(17)).foregroundStyle(ink).multilineTextAlignment(.leading)
                }
            }
        }
    }

    @ViewBuilder private var action: some View {
        if case .working(let done) = screen {
            Progress(done: done, ink: ink)
        } else {
            HStack(spacing: 13) {
                if let other = words.other { choice(other, filled: false, act: pressOther) }
                if let button = words.button {
                    choice(button, filled: true, act: press).keyboardShortcut(.defaultAction)
                }
            }
        }
    }

    /// 44 points high, so that a finger finds it as well as a pointer.
    private func choice(_ name: String, filled: Bool, act: @escaping () -> Void) -> some View {
        Button(action: act) {
            Text(name).font(Letters.title(17)).foregroundStyle(filled ? .white : ink)
                .padding(.horizontal, 34).frame(height: 44)
                .background(filled ? Self.indigo : ink.opacity(0.08), in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// How far it is. The line never runs ahead of the work.
struct Progress: View {
    let done: Double
    let ink: Color

    var body: some View {
        ZStack(alignment: .leading) {
            Capsule().fill(ink.opacity(0.12))
            Capsule().fill(MoveIn.indigo).frame(width: 233 * min(max(done, 0), 1))
        }
        .frame(width: 233, height: 8).frame(height: 44)
        .accessibilityElement().accessibilityValue("\(Int(done * 100)) %")
    }
}
