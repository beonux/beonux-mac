<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# beonux-mac

You open an app on your Mac, press one button, and your Mac starts Beonux, with macOS and everything in it still there.

**In preparation: there is nothing to download yet.** The part that makes room and takes Beonux away again works on a disk that is only a file. Nobody has tried it on a real Mac.

## Which Macs

Macs with an Intel processor and Apple's T2 chip, made from 2018 to 2020, with macOS 13 or later. Macs with an Apple processor (M1 and later) cannot start Beonux.

## What works, and what does not yet

| Part | State |
| :--- | :--- |
| Find out by itself how much space Beonux may take | works |
| Make room beside macOS, and give it all back | works on a disk that is only a file |
| Leave another Linux on the same Mac alone | works in a test |
| Every screen in English and French, light and dark | drawn, not yet in a window |
| Fetch Beonux, check its signatures and go on after a break | works with a trial release; Beonux itself has no release yet |
| Write Beonux into its place and read it back | works on a disk that is only a file |
| Copy the Wi-Fi files from macOS | a [script](https://github.com/beonux/beonux-core/blob/main/docs/MAC.md) in beonux-core does it for a USB key |
| Put the start files in place | not yet |
| Start Beonux without holding a key | not yet |

[What a person does and sees](docs/EXPERIENCE.md) describes the whole way, and what was cut from it.

## How it keeps macOS safe

macOS's own `diskutil` makes every change to the disk. Each step leaves a disk that starts macOS. The app writes down the number of every partition that it makes, and removes only those.

Nothing on the disk changes before everything has arrived and its signature is right. macOS checks the signature, and from macOS 26 on also the quantum-safe one. An older macOS does not know that kind, so there the app checks only the first. Beonux itself checks both at every update.

macOS keeps at least 30 GB free, so that it can still update itself.

## Build it

It needs a Mac with the command line tools of Xcode, and no other package.

```sh
make check      # every test; makes a disk out of a file and removes it again
make pictures   # draws every screen into build/pictures
```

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
| [beonux-qr](https://github.com/beonux/beonux-qr) | QR codes, as a Rust library. | System |
| [beonux-passkey](https://github.com/beonux/beonux-passkey) | Passkeys kept on the computer. In preparation. | System |
| [beonux-decisions](https://github.com/beonux/beonux-decisions) | The rules for updates and for going back, with their proofs. | System |
| [beonux-upgrade](https://github.com/beonux/beonux-upgrade) | Updates: look for one, try it, keep it or go back. | Maintenance |
| [beonux-recovery](https://github.com/beonux/beonux-recovery) | Tools that repair a computer that does not start. | Maintenance |
| [beonux-press](https://github.com/beonux/beonux-press) | Pictures, artwork and facts for reviewers. | Project |
| [beonux-i18n](https://github.com/beonux/beonux-i18n) | The words of every translation, their style rules and one check. | Project |
| [.github](https://github.com/beonux/.github) | The page of the organisation and the rules of the community. | Project |

## License

[MIT or Apache 2.0](LICENSE), at your choice.
