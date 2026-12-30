# Instructions for beonux-mac

A Mac app that puts Beonux beside macOS. Follow `sebastienrousseau/standards` and the rules of beonux-core.

- Read `docs/EXPERIENCE.md` first. Every new screen, step or word is reviewed there before it is built: what is in the way, what to cut, and the detail that makes it.
- Work on `feat/v0.0.1`, never on `main`. Run `make check`, and look at `make pictures` after any change to a screen.
- Never run a change on a real disk. The tests make a disk out of a file.
- Only what is in the record of the app is ever removed. The kind of a partition does not say whose it is.
- No package. macOS brings what is needed.
- No Apple file is copied into this repository.
