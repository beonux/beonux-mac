<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# ADR 0003: No App Store, and no Homebrew yet

- **Status:** Accepted
- **Date:** 2026-12-31
- **Decided by:** The author of the code. The owner confirms it with the signed release

## Context

People look for an app in the App Store, and those who work in a terminal look in Homebrew. An app from the App Store lives in a closed space and may not change the disk, which is all that this one does.

## Decision

The app will come from the release page of this repository, looked at by Apple (notarised). There is no version for the App Store. A cask for Homebrew can follow once there is an app that Apple has looked at.

## What follows

- The project needs a Developer ID from Apple before the first app.
- Until then there is only source, and the README says so.
