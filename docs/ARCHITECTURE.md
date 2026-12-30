<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# Architecture (beonux-mac)

An app for macOS that makes room beside macOS, fetches Beonux and writes it there. It is not finished. The [README](../README.md) lists what works and what does not.

```mermaid
%%{init: {"flowchart": {"nodeSpacing": 48, "rankSpacing": 76}}}%%
flowchart TB
    NET["<b>Release page</b><br/>List, signatures and files"]:::ingress
    FETCH["<b>Fetch</b><br/>Sources/Beside/Fetch.swift"]:::control
    SEAL["<b>Seal</b><br/>Sources/Beside/Seal.swift"]:::security
    PLACE["<b>Place</b><br/>Sources/Beside/Place.swift"]:::control
    WRITE["<b>Write</b><br/>Sources/Beside/Write.swift"]:::security
    DISK["<b>Disk of the Mac</b><br/>macOS and Beonux"]:::storage
    NET --> FETCH
    FETCH -->|"list and signatures"| SEAL
    SEAL -->|"only what is signed"| WRITE
    PLACE -->|"makes partitions"| DISK
    WRITE -->|"fills them and reads back"| DISK
    classDef ingress fill:#E8F0FE,stroke:#1D4ED8,stroke-width:2px,color:#0F172A
    classDef control fill:#FEF3E2,stroke:#9A4A00,stroke-width:2px,color:#0F172A
    classDef security fill:#E7F6EC,stroke:#166534,stroke-width:2px,color:#0F172A
    classDef storage fill:#EEF2F6,stroke:#334155,stroke-width:2px,color:#0F172A
```

Figure 1. The way of Beonux onto the disk. Nothing goes onto the disk before the signature of the list and the fingerprint of each file are right.

**Legend:** blue is what comes from outside, amber does the work, green checks it, grey is what is kept. An arrow shows what goes where.

**Terms & units:** T2: Apple's security chip in Intel Macs from 2018 on. Partition: a part of a disk that a system has for itself. SHA-256: a fingerprint of 256 bits. Ed25519 and ML-DSA-87: two kinds of signature; the second is made to hold against quantum computers. GB: 1,000,000,000 bytes, as macOS counts.

## The parts

| Part | What is in it |
| :--- | :--- |
| `Beside` | Everything that decides or acts. It uses only what macOS brings ([Package.swift](../Package.swift)) |
| `BesideWindow` | One screen at a time, drawn with SwiftUI |
| `pictures` | For us: draws each screen into a picture |

There is no app yet that joins them. The tests call `Beside`.

## The data

- **Mac** ([Mac.swift](../Sources/Beside/Mac.swift)): what macOS says about the Mac: its disk, how much macOS needs, power and processor. It is read, and nothing is changed.
- **Space** ([Space.swift](../Sources/Beside/Space.swift)): how much Beonux takes. Half of what can be spared, between 32 GB and 128 GB. 30 GB stay free for macOS.
- **Parts** ([Parts.swift](../Sources/Beside/Parts.swift)): the partitions that Beonux needs, with their kinds and sizes.
- **Record** ([Place.swift](../Sources/Beside/Place.swift)): a file in macOS with the numbers of the partitions that the app made. It is the only thing the app keeps after its work.
- **Release** ([Release.swift](../Sources/Beside/Release.swift)): the names and fingerprints of the files, from the signed list.
- **Checked** ([Fetch.swift](../Sources/Beside/Fetch.swift)): files that have arrived and are right. Only `Fetch` can make one, and `Write` takes nothing else.

## How it works

1. `Mac.read` asks macOS with its own programs, such as `diskutil`.
2. `Fetch.all` fetches the list and its signatures, checks them, and then fetches each file. After a break it goes on from the last byte.
3. `Place.add` makes macOS smaller and adds one partition after the other. `diskutil` makes every change. The number of each new partition goes into the record at once.
4. `Write.all` unpacks each part onto its partition, fills the rest with zeros, and reads everything back.
5. `Place.remove` removes the partitions in the record, last one first, and gives macOS its space again.

Programs are started with their words one by one, never through a shell (`runProgram` in [Place.swift](../Sources/Beside/Place.swift)).

## What is not there yet

- The start files are not put in place.
- Nothing was written to the disk of a real Mac. The tests use a disk that is only a file ([PlaceTests.swift](../Tests/BesideTests/PlaceTests.swift), [FetchTests.swift](../Tests/BesideTests/FetchTests.swift)).
- Beonux has no release yet. The tests use a small signed one of their own ([Release](../Tests/BesideTests/Release)).
