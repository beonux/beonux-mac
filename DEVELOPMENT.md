<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# Development (beonux-mac)

| Command | What it does |
| :--- | :--- |
| `make check` | Everything below that takes no more than a few minutes: the pages, then every test. It fails if a line of `Sources/Beside` is reached by none |
| `make pages` | What needs no Mac: links, form and names of the pages, the size of each function, and the tests of our scripts |
| `make lint` | The form of the Swift code, with the formatter that comes with Swift. `swift format -i -r Sources Tests Package.swift` puts it right |
| `make bench` | How fast a file is checked, and written and read back |
| `make full` | The same tests with every part in its real size. It writes and reads back 4 GB |
| `make pictures` | Draws every screen into `build/pictures`, in both languages and both themes |

You need a Mac with the command line tools of Xcode, and no other package. The tests never touch the disk of your Mac: they make a disk that is only a file, and remove it.

`.devcontainer` has what `make pages` needs, for work on the pages without a Mac.

## What a stranger can send

[StrangerTests](Tests/BesideTests/StrangerTests.swift) damages the list of files, its signature and the answer of `diskutil` in 2,000 ways in each run, always the same ones. `BEONUX_ROUNDS=100000 make check` tries more. ClusterFuzzLite cannot do this: it builds on Linux, and the code needs the CryptoKit of macOS.

## Sizes

A function has at most 60 lines, a cyclomatic complexity of 10, a cognitive one of 15 and a Halstead difficulty of 30, and a file 500 lines. [check_swift.py](scripts/check_swift.py) measures Swift, [check_complexity.py](scripts/check_complexity.py) Python. There is no list of exceptions.

## Quantum-safe signature

The check of the quantum-safe signature runs only on macOS 26 or later. On an older macOS its test does not run. CI therefore tests on macOS 26 and on macOS 15, the oldest that GitHub has with this Swift. The app is built for macOS 13, and nobody has tried it on 13 or 14.

[Architecture](docs/ARCHITECTURE.md) says how the parts fit together, the [threat model](docs/THREAT_MODEL.md) what they protect against, [what a person does and sees](docs/EXPERIENCE.md) describes the whole way, and [AGENTS.md](AGENTS.md) has the rules of the repository.
