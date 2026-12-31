// SPDX-License-Identifier: MIT OR Apache-2.0

import AppKit
import CoreText
import SwiftUI

/// The letters and the mark of Beonux, which the app brings along.
enum Letters {
    static func title(_ size: CGFloat) -> Font { font("beonux-display", size: size, weight: 600) }
    static func text(_ size: CGFloat) -> Font { font("beonux-sans", size: size, weight: 400) }

    /// Four times as large as it is shown, so that it stays sharp.
    static func mark(dark: Bool) -> NSImage {
        guard let image = file("beonux-symbol-\(dark ? "white" : "black")", "svg").flatMap(NSImage.init(contentsOf:))
        else {
            return NSImage()
        }
        image.size = NSSize(width: 220 * image.size.width / image.size.height, height: 220)
        return image
    }

    private static func font(_ name: String, size: CGFloat, weight: Int) -> Font {
        guard let url = file(name, "ttf"),
            let found = CTFontManagerCreateFontDescriptorsFromURL(url as CFURL) as? [CTFontDescriptor],
            let first = found.first
        else { return .system(size: size, weight: weight > 500 ? .semibold : .regular) }
        // "wght" as the number that OpenType gives it.
        let thick = [kCTFontVariationAttribute: [0x7767_6874: weight]] as CFDictionary
        return Font(CTFontCreateWithFontDescriptor(CTFontDescriptorCreateCopyWithAttributes(first, thick), size, nil))
    }

    private static func file(_ name: String, _ kind: String) -> URL? {
        Bundle.module.url(forResource: name, withExtension: kind, subdirectory: "Resources")
    }
}
