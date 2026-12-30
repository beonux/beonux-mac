<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# Threat model (beonux-mac)

## What is protected

macOS and the files of the person on the same disk, and the Beonux that is written beside them. The app changes the partitions of a disk, so a fault can cost everything on it.

What comes over the network counts as hostile until its signature is right. [Figure 1 of the architecture](ARCHITECTURE.md) shows the way.

## Threats

| # | Threat | What stops it | Shown by |
| :--- | :--- | :--- | :--- |
| T1 | Somebody exchanges the files of a release | The list is signed, and each file must have its fingerprint from the list | `aFileThatWasExchangedIsRefused` and `aListThatWasChangedIsRefusedBeforeAnythingElseIsFetched` in [FetchTests.swift](../Tests/BesideTests/FetchTests.swift) |
| T2 | A changed or made-up signature | macOS checks it, and one that cannot be read is a wrong one | `noChangedSignatureIsAccepted` in the same file |
| T3 | A quantum computer makes the first signature | From macOS 26 on, the app also checks an ML-DSA-87 signature | `bothSignaturesAreChecked` in the same file |
| T4 | The app holds a wrong key | The key has the published fingerprint | `theKeyInTheAppHasThePublishedFingerprint` in the same file |
| T5 | A list with two versions, a file twice, or a path in a name | It is refused | `aListThatIsNotClearIsRefused` in the same file, [Release.swift](../Sources/Beside/Release.swift) |
| T6 | Unchecked files reach the disk | `Write` takes only `Checked`, and only `Fetch` makes one | [Fetch.swift](../Sources/Beside/Fetch.swift), [Write.swift](../Sources/Beside/Write.swift) |
| T7 | The files of macOS are lost | `diskutil` makes every change; a file on the trial disk is still there after moving in and out | `beonuxMovesInAndOutAndTheFilesOfMacOSStay` in [PlaceTests.swift](../Tests/BesideTests/PlaceTests.swift) |
| T8 | The power goes in the middle | What was begun can be removed after each step | `whatWasBegunCanAlwaysBeRemoved` in the same file, with a made-up disk |
| T9 | The app removes the partition of another Linux | It removes only the numbers in its own record | `anotherLinuxOnTheSameMacIsNeverOurs` in [MacTests.swift](../Tests/BesideTests/MacTests.swift) |
| T10 | macOS gets too little room to update itself | 30 GB stay free | `macOSAlwaysKeepsItsRoom` in the same file |
| T11 | The disk does not keep what was written | Everything is read back and compared | `aDiskThatForgetsIsFound` in [FetchTests.swift](../Tests/BesideTests/FetchTests.swift) |
| T12 | A disk that the app does not understand | It stops and changes nothing | `anUnknownDiskIsLeftAlone` in [MacTests.swift](../Tests/BesideTests/MacTests.swift) |

## What is not stopped

- **An older macOS checks one signature.** Before macOS 26 the app does not check the quantum-safe one.
- **The first signature is not tried by itself.** On macOS 26 a changed one is refused in the tests, but the quantum-safe one is missing there too. So the tests do not show that the first check works alone.
- **An old release.** The app takes the version that the release page calls the latest. An older list with a right signature would be accepted.
- **Another program of the same person.** It could change a file in the folder between its check and its use. `Write` compares the disk with the file, not with the signed list again.
- **The power goes between two lines.** If it goes after `diskutil` has made a partition and before its number is in the record, the app does not know that partition as its own and leaves it there.
- **A lost record.** Without it, the app removes nothing.
- **No backup.** The app makes none. A person should have one before a disk is changed.
- **A real Mac.** Everything above was tried on a disk that is only a file, and none of it on the disk of a real Mac.

## Reports

A way to get something unsigned onto the disk, or to lose a file of macOS, is a vulnerability. [SECURITY.md](../SECURITY.md) says how to report it in private.
