<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# What beonux-mac takes from others, and why

The app has no package from anybody. `make check` compares the second table with the files of the repository: a new dependency without a reason fails, and so does a line about one that is gone. A new one also needs the owner's yes, by name.

## In the app

| What | Needed for |
| :--- | :--- |
| Foundation, SwiftUI and CryptoKit | files, the screens and the signatures. They are part of macOS |
| `diskutil`, `gzip`, `curl` | the programs of macOS that change the disk, unpack and fetch |
| `nvram`, `pmset`, `sysctl` | the programs of macOS that say what the Mac allows, whether it has power, and which processor it has |
| Beonux Sans | the text on the screens. It is ours, under OFL-1.1 |

## For CI and releases

| Name | Version | Why |
| :--- | :--- | :--- |
| `actions/checkout` | by commit | Fetches the source |
| `actions/upload-artifact` | by commit | Keeps the files of a release with the run |
| `actions/download-artifact` | by commit | Hands them to the next job |
| `actions/attest-build-provenance` | by commit | Signs who built the files of a release |
| `github/codeql-action` | by commit | Looks for weaknesses, and takes the reports of the other scanners |
| `ossf/scorecard-action` | by commit | Measures how this repository is kept |
| `ubuntu` | 26.04, by digest | The development container, for all that needs no Mac |

`ruff`, in `.github/ruff.txt` with its checksum, checks our Python in CI. `reuse` 6.3.0, with `chardet` 7.8.0, checks that every file names its owner and licence.
