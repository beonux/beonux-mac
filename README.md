<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

<p align="center">
  <img src="https://cloudcdn.pro/beonux-icons/v1/logos/beonux-icons.svg" alt="Beonux b logo" width="128" />
</p>

<h1 align="center">beonux-mac</h1>

<p align="center">
  You will open an app on your Mac, press one button, and your Mac will start Beonux, with macOS and everything in it still there. In preparation.
</p>

<p align="center">
  <a href="https://github.com/beonux/beonux-mac/actions"><img src="https://img.shields.io/github/actions/workflow/status/beonux/beonux-mac/ci.yml?style=for-the-badge&amp;logo=github" alt="Build" height="28" /></a>
  <a href="https://github.com/beonux/beonux-mac/tree/main"><img src="https://img.shields.io/badge/source-v0.0.1-fc8d62?style=for-the-badge&amp;logo=github" alt="Source v0.0.1" height="28" /></a>
  <a href="DEVELOPMENT.md"><img src="https://img.shields.io/badge/docs-guide-4349C8?style=for-the-badge&amp;labelColor=555555&amp;logo=readthedocs" alt="Docs" height="28" /></a>
  <a href="https://scorecard.dev/viewer/?uri=github.com/beonux/beonux-mac"><img src="https://img.shields.io/ossf-scorecard/github.com/beonux/beonux-mac?style=for-the-badge&amp;label=OpenSSF%20Scorecard&amp;logo=openssf" alt="OpenSSF Scorecard" height="28" /></a>
  <a href="https://www.bestpractices.dev/projects/19065"><img src="https://img.shields.io/cii/percentage/19065?style=for-the-badge&amp;label=OpenSSF%20Best%20Practices&amp;logo=openssf" alt="OpenSSF Best Practices" height="28" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT%20OR%20Apache--2.0-blue.svg?style=for-the-badge" alt="License: MIT OR Apache-2.0" height="28" /></a>
  <a href="#requirements"><img src="https://img.shields.io/badge/macOS-13-93450a.svg?style=for-the-badge&amp;logo=apple" alt="macOS 13 or later" height="28" /></a>
</p>

<p align="center">
  There is no demo yet: the app has no window so far. <code>make pictures</code> draws its screens.
</p>

---

## Contents

**Getting started**

- [Install](#install)
- [Requirements](#requirements)
- [Quick Start](#quick-start)

**The beonux-mac ecosystem**

- [The beonux-mac ecosystem](#the-beonux-mac-ecosystem)

**Reference**

- [Capabilities at a glance](#capabilities-at-a-glance)
- [Ecosystem comparison](#ecosystem-comparison)
- [Benchmarks](#benchmarks)
- [Features](#features)
- [Configuration](#configuration)
- [Examples](#examples)

**Operational**

- [When not to use beonux-mac](#when-not-to-use-beonux-mac)
- [Development](#development)
- [Security](#security)
- [Documentation](#documentation)
- [Stability guarantees](#stability-guarantees)
- [License](#license)

---

## Install

**In preparation: there is nothing to download yet.** The part that makes room and takes Beonux away again works on a disk that is only a file. Nobody has tried it on a real Mac.

To start Beonux on such a Mac from a USB stick, read [Beonux on a Mac](https://github.com/beonux/beonux-core/blob/main/docs/MAC.md).

---

## Requirements

Macs with an Intel processor and Apple's T2 chip, with macOS 13 or later. Most Intel Macs made from 2018 to 2020 have that chip. Macs with an Apple processor (M1 and later) cannot start Beonux.

To build it, you need a Mac with the command line tools of Xcode, and no other package.

---

## Quick Start

There is no app to open yet. You can run its tests and look at its screens:

```sh
make check      # every test; makes a disk out of a file and removes it again
make pictures   # draws every screen into build/pictures
```

The tests never touch the disk of your Mac.

---

## The beonux-mac ecosystem

Start with the [Beonux website](https://beonux.com/) for a tour of the desktop, or read the [USB guide](https://github.com/beonux/beonux-core/blob/main/docs/LIVE-ISO.md) to try it on your computer.

| Component | Purpose | Use case |
| :--- | :--- | :--- |
| [beonux.github.io](https://github.com/beonux/beonux.github.io) | The website, beonux.com. | Discover |
| [beonux-wiki](https://github.com/beonux/beonux-wiki) | The handbook, from the first start to troubleshooting. | Discover |
| [beonux-typography](https://github.com/beonux/beonux-typography) | How Beonux uses type, as a website in English and French. | Discover |
| [beonux-core](https://github.com/beonux/beonux-core) | The system image, its installer and its image tests. | Install |
| [beonux-mac](https://github.com/beonux/beonux-mac) | A Mac app that puts Beonux beside macOS. In preparation. | Install |
| [beonux-iso](https://github.com/beonux/beonux-iso) | The earlier builder of a live USB key. Archived: beonux-core does this now. | Install |
| [beonux-calamares](https://github.com/beonux/beonux-calamares) | The earlier graphical installer. Archived: beonux-core does this now. | Install |
| [beonux-shell](https://github.com/beonux/beonux-shell) | The top bar, dock, launcher, control centre and lock screen. | Desktop |
| [beonux-makiniri](https://github.com/beonux/beonux-makiniri) | The window manager of Beonux, and a Mac app with the same layout. | Desktop |
| [beonux-settings](https://github.com/beonux/beonux-settings) | System Settings, one app for every setting. | Desktop |
| [beonux-ai](https://github.com/beonux/beonux-ai) | The offline assistant, off until you turn it on. | Desktop |
| [beonux-fonts](https://github.com/beonux/beonux-fonts) | Beonux Sans, its terminal cut, and fonts for other languages. | Desktop |
| [beonux-icons](https://github.com/beonux/beonux-icons) | The icons, for light and dark. | Desktop |
| [beonux-wallpapers](https://github.com/beonux/beonux-wallpapers) | The wallpapers, each for light and dark. | Desktop |
| [beonux-plymouth](https://github.com/beonux/beonux-plymouth) | The picture while the computer starts. | Desktop |
| [beonux-common](https://github.com/beonux/beonux-common) | The code that the Beonux apps share. In preparation. | Apps |
| [beonux-preview](https://github.com/beonux/beonux-preview) | Pictures and PDF files. In preparation. | Apps |
| [beonux-video](https://github.com/beonux/beonux-video) | Video Player. In preparation. | Apps |
| [beonux-music](https://github.com/beonux/beonux-music) | Audio Player. In preparation. | Apps |
| [beonux-terminal](https://github.com/beonux/beonux-terminal) | Terminal, for people who type commands. In preparation. | Apps |
| [beonux-calculator](https://github.com/beonux/beonux-calculator) | Calculator, with exact fractions, units and a list of sums. In preparation. | Apps |
| [beonux-calendar](https://github.com/beonux/beonux-calendar) | Calendar, kept in one file on the computer. In preparation. | Apps |
| [beonux-clock](https://github.com/beonux/beonux-clock) | Clock: world times, alarms, a stopwatch and timers. In preparation. | Apps |
| [beonux-qr](https://github.com/beonux/beonux-qr) | QR codes, as a Rust library. | System |
| [beonux-passkey](https://github.com/beonux/beonux-passkey) | Passkeys kept on the computer. In preparation. | System |
| [beonux-decisions](https://github.com/beonux/beonux-decisions) | The rules for updates and for going back, with their proofs. | System |
| [beonux-upgrade](https://github.com/beonux/beonux-upgrade) | Updates: look for one, try it, keep it or go back. | Maintenance |
| [beonux-recovery](https://github.com/beonux/beonux-recovery) | Tools that repair a computer that does not start. | Maintenance |
| [beonux-press](https://github.com/beonux/beonux-press) | Pictures, artwork and facts for reviewers. | Project |
| [beonux-inventory](https://github.com/beonux/beonux-inventory) | Search everything that Beonux is made of. | System |
| [beonux-i18n](https://github.com/beonux/beonux-i18n) | The words of every translation, their style rules and one check. | Project |
| [.github](https://github.com/beonux/.github) | The page of the organisation and the rules of the community. | Project |

---

## Capabilities at a glance

| Area | Capability | Status |
| :--- | :--- | :--- |
| Space | Find out by itself how much space Beonux may take | Works |
| Space | Make room beside macOS, and give it all back | Works on a disk that is only a file |
| Space | Leave another Linux on the same Mac alone | Works in a test |
| Screens | Every screen in English and French, light and dark | Drawn, not yet in a window |
| Download | Fetch Beonux, check its signatures and go on after a break | Works with a trial release; Beonux itself has no release yet |
| Disk | Write Beonux into its place and read it back | Works on a disk that is only a file |
| Wi-Fi | Copy the Wi-Fi files from macOS | A [script](https://github.com/beonux/beonux-core/blob/main/docs/MAC.md) in beonux-core does it for a USB stick |
| Start | Put the start files in place | Not yet |
| Start | Start Beonux without holding a key | Not yet |

[What a person does and sees](docs/EXPERIENCE.md) describes the whole way, and what was cut from it.

---

## Ecosystem comparison

There is no comparison with another project yet. [What a person does and sees](docs/EXPERIENCE.md) compares the app with today’s way, a USB stick, step by step.

---

## Benchmarks

`make bench` measures the two steps that take time, on a test file of 256 MiB, half of which can be compressed. The target is a file, so the numbers say how fast the program is, and nothing about the disk of your Mac. Nobody has measured it on a Mac with a T2 chip yet.

| Step | Apple M1 Pro, 31 December 2026 |
| :--- | :--- |
| Check the fingerprint of a file | 3,100 MiB each second |
| Unpack, write and read back | 420 MiB each second |

---

## Features

### How it keeps macOS safe

macOS's own `diskutil` makes every change to the disk. Each step leaves a disk that starts macOS. The app writes down the number of every partition that it makes, and removes only those.

Nothing on the disk changes before everything has arrived and its signature is right. macOS checks the signature, and from macOS 26 on also the quantum-safe one. An older macOS does not know that kind, so there the app checks only the first. Beonux itself checks both at every update.

macOS keeps at least 30 GB free, so that it can still update itself.

### What it decides by itself

The app finds out how much space is free, how much macOS needs and how much Beonux needs, so there is no slider.

---

## Configuration

There are no settings. Its screens are drawn in English and French, each in light and dark.

---

## Examples

There is no code to copy: this is an app. `make pictures` draws every screen into `build/pictures`, in both languages and both themes.

---

## When not to use beonux-mac

- **On a Mac that you need, today.** Nobody has tried it on a real Mac.
- **On a Mac with an Apple processor.** M1 and later cannot start Beonux.
- **Without a backup.** The app makes none. Make one before any disk is changed.
- **If the Mac must keep every protection.** A Mac from 2018 to 2020 starts another system only after its owner has allowed it, and that lowers a protection of the Mac.

---

## Development

[DEVELOPMENT.md](DEVELOPMENT.md) lists each command. `make check` runs every test, and fails if one of them leaves out a line of `Sources/Beside`. `make full` tries every part in its real size: it writes and reads back 4 GB.

---

## Security

A fault here can cost everything on a disk. The [threat model](docs/THREAT_MODEL.md) names each threat, the test that shows what stops it, and what is not stopped.

Report vulnerabilities according to [`SECURITY.md`](SECURITY.md).

---

## Documentation

- [Manual](docs/USER-MANUAL.md): which Macs, what will happen, and how to go back
- [What a person does and sees](docs/EXPERIENCE.md): the whole way, and what was cut from it
- [Architecture](docs/ARCHITECTURE.md): how the parts fit together
- [Decisions](docs/adr/README.md): what was decided, and why
- [Threat model](docs/THREAT_MODEL.md): what it protects against, and what not
- [Development](DEVELOPMENT.md): the commands
- [Packaging](docs/PACKAGING.md), [checking a release](docs/VERIFYING.md) and [what we take from others](docs/DEPENDENCIES.md)
- [Contributing](CONTRIBUTING.md) and [support](SUPPORT.md)
- [Changelog](CHANGELOG.md)

---

## Stability guarantees

This is `0.0.1`, before its first release. Everything about the app may change before `1.0.0`, and the [changelog](CHANGELOG.md) says how.

---

## License

[MIT or Apache 2.0](LICENSE), at your choice.
