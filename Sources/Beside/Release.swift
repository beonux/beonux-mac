// SPDX-License-Identifier: MIT OR Apache-2.0

/// The files of one version of Beonux that a Mac needs, from the signed list.
struct Release: Equatable {
    struct File: Equatable {
        let name: String
        let digest: String
    }

    let version: String
    /// The system with everything that starts it, in one file.
    let start: File
    /// What goes onto each of `Parts.all`, by the name of the part, packed as every Mac can unpack it.
    let parts: [String: File]

    /// The image that runs on every Intel Mac with a T2 chip.
    static let image = "beonux-v3"

    /// Read `SHA256SUMS`. It must name each file once and only one version.
    init?(list: String) {
        let files = list.split(separator: "\n").compactMap { line -> File? in
            let words = line.split(separator: " ", omittingEmptySubsequences: true)
            guard words.count == 2, words[0].count == 64, !words[1].contains("/") else { return nil }
            return File(name: String(words[1]), digest: String(words[0]))
        }
        let ours = files.filter { $0.name.hasPrefix(Release.image + "_") }
        guard let start = Release.one(ours, { $0.hasSuffix(".efi") }) else { return nil }
        let stem = start.name.dropLast(".efi".count)
        var parts: [String: File] = [:]
        for part in Parts.all {
            guard let file = Release.one(ours, { $0.hasPrefix("\(stem).\(part.name).") && $0.hasSuffix(".raw.gz") })
            else { return nil }
            parts[part.name] = file
        }
        (self.start, self.parts) = (start, parts)
        version = String(stem.dropFirst(Release.image.count + 1))
    }

    var files: [File] { [start] + Parts.all.compactMap { parts[$0.name] } }

    private static func one(_ files: [File], _ fits: (String) -> Bool) -> File? {
        let found = files.filter { fits($0.name) }
        return found.count == 1 ? found[0] : nil
    }
}
