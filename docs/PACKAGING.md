<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# Packaging beonux-mac

There is no app to pack yet. Nothing joins its parts, so a release is the source only. This page says what is in it, and what an app will need.

## What a release has

| File | What it is |
| :--- | :--- |
| `beonux-mac-VERSION.tar.gz` | The source, as Git has it at the tag. The same commit gives the same archive |
| `beonux-mac-VERSION.spdx.json` | Every file with its checksum |
| `beonux-mac-VERSION.cdx.json` | The same list in the form CycloneDX, for programs that read only that one |
| `SHA256SUMS` | The checksums of all of them |

[VERIFYING.md](VERIFYING.md) shows how to check who signed and built them.

## Build it

```sh
swift build -c release
make check
```

You need a Mac with the command line tools of Xcode 26 or later, and nothing else: there is no package to fetch, so it also builds offline. The tests make a disk out of a file, and never touch that of the Mac.

## What an app will need

- **Apple's notarisation.** macOS stops an app from the internet that Apple has not looked at. That needs a certificate, a Developer ID, which the project does not have yet.
- **The app itself**, for Intel and Apple processors: on a Mac with an Apple processor it has to open to say that it cannot help.
- **No Homebrew cask, and no App Store.** An app from the App Store may not change the disk. A cask can follow once there is an app that Apple has looked at.

A recipe for a Linux distribution makes no sense: every step is done by a program of macOS.

## Licence

`MIT OR Apache-2.0`, both in `LICENSES/`. The fonts in the app are under `OFL-1.1`, and the mark of Beonux keeps all rights.
