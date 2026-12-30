<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# Development (beonux-mac)

| Command | What it does |
| :--- | :--- |
| `make check` | Checks the names, runs every test, and fails if a line of `Sources/Beside` is reached by none |
| `make full` | The same tests with every part in its real size. It writes and reads back 4 GB |
| `make pictures` | Draws every screen into `build/pictures`, in both languages and both themes |

You need a Mac with the command line tools of Xcode, and no other package. The tests never touch the disk of your Mac: they make a disk that is only a file, and remove it.

The check of the quantum-safe signature runs only on macOS 26 or later. On an older macOS its test does not run.

[Architecture](docs/ARCHITECTURE.md) says how the parts fit together, the [threat model](docs/THREAT_MODEL.md) what they protect against, [what a person does and sees](docs/EXPERIENCE.md) describes the whole way, and [AGENTS.md](AGENTS.md) has the rules of the repository.
