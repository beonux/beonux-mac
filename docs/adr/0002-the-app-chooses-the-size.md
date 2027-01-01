<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# ADR 0002: The app chooses the size

- **Status:** Accepted
- **Date:** 2026-12-30
- **Decided by:** The author of the code. The owner confirms it with the signed release

## Context

Installers ask how large the new system shall be. Most people cannot know that, and a wrong answer shows only months later, when one of the two systems is full.

## Decision

Beonux takes half of the space that can be spared, between 32 GB and 128 GB, and 30 GB stay free for macOS. There is no slider. The app says how much it takes before it changes anything.

## What follows

- A person has one question less, and cannot choose a size that stops macOS from updating.
- Whoever wants another size cannot have it with this app.
- The numbers stand in one place, [Space.swift](../../Sources/Beside/Space.swift), with their tests.
