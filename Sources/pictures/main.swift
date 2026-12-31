// SPDX-License-Identifier: MIT OR Apache-2.0

import AppKit
import Beside
import BesideWindow
import SwiftUI

/// Draws every screen into a PNG: swift run pictures FOLDER
let folder = URL(fileURLWithPath: CommandLine.arguments[1])
let screens: [(String, Screen)] = [
    ("1-welcome", .welcome(Space(before: 250 * Space.gigabyte, macOS: 186 * Space.gigabyte))),
    ("2-working", .working(0.62)), ("3-allow", .allow), ("4-ready", .ready), ("5-here", .here),
    ("6-room", .stopped(.tooLittle(gigabytes: 7))), ("7-power", .stopped(.battery)),
    ("8-apple", .stopped(.appleProcessor)), ("9-disk", .stopped(.unknownDisk)),
]

@MainActor func draw() throws {
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    for french in [false, true] {
        for dark in [false, true] {
            for (name, screen) in screens {
                let view = MoveIn(screen, french: french).environment(\.colorScheme, dark ? .dark : .light)
                let renderer = ImageRenderer(content: view)
                renderer.scale = 2
                guard let image = renderer.cgImage else { fatalError("\(name) was not drawn") }
                let file = folder.appendingPathComponent(
                    "\(name)-\(french ? "fr" : "en")-\(dark ? "dark" : "light").png")
                try NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])?.write(to: file)
            }
        }
    }
}
try draw()
