# Changelog

## [0.0.1] - Unreleased

### Highlights

* **Beside macOS, not instead of it**: it finds out how much space is free, makes room and gives everything back. Tried on a disk that is only a file; there is no app to open yet.
* **Only what Beonux signed**: every file is checked before the disk is changed, and read back afterwards.

### Changes

- Three decisions have a page of their own, in `docs/adr`: who changes the disk, who chooses the size, and where the app will come from.
- The tests also run on macOS 15, where the app checks one signature. `make lint` looks at the form of the Swift code.
- A manual, and pages on packaging, on checking a release and on what we take from others.
- `make bench` measures how fast a file is checked and written. `make pages` runs every check that needs no Mac.
- What a stranger could send is tried in 2,000 damaged forms in each run.
- A release has its source, two lists of its files and their checksums. Each change of its files is a trial.
- Finds out how much space Beonux may take, makes room beside macOS, and gives it back.
- After a removal it looks whether macOS has the space again, and asks once more. An Intel Mac said yes and had not.
- Every screen in English and French, in light and dark.
- It fetches Beonux, goes on after a break, and refuses anything that Beonux did not sign.
- It writes Beonux into its place, clears what was there before, and reads everything back. Tried on a disk that is only a file.
