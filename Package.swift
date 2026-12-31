// swift-tools-version: 6.0
// SPDX-License-Identifier: MIT OR Apache-2.0

// No package dependencies: only what macOS brings. macOS 13 runs on every Mac with a T2 chip.

import PackageDescription

let strict: [SwiftSetting] = [.unsafeFlags(["-warnings-as-errors"])]

let package = Package(
    name: "beonux-mac",
    platforms: [.macOS("13.0")],
    targets: [
        .target(name: "Beside", resources: [.copy("Keys")], swiftSettings: strict),
        .target(name: "BesideWindow", dependencies: ["Beside"], resources: [.copy("Resources")], swiftSettings: strict),
        // For us only: draws every screen into a picture, in both languages and both themes.
        .executableTarget(name: "pictures", dependencies: ["BesideWindow"], swiftSettings: strict),
        .testTarget(
            name: "BesideTests", dependencies: ["Beside"], resources: [.copy("Release")], swiftSettings: strict),
    ]
)
