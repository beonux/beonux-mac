<!-- SPDX-License-Identifier: MIT OR Apache-2.0 -->

# ADR 0001: Only programs of macOS change the disk

- **Status:** Accepted
- **Date:** 2026-12-30
- **Decided by:** The author of the code. The owner confirms it with the signed release

## Context

A fault in the table of partitions can cost everything on a disk. Apple changes its file system with macOS, and only Apple knows all of it. Code of our own, or of somebody else, would have to follow.

## Decision

`diskutil` makes every change to the partitions of the Mac. The app uses what macOS brings and no package of anybody else. It starts each program with its words one by one, never through a shell.

## What follows

- Each step leaves a disk that starts macOS, as far as `diskutil` keeps its word. The tests look at a disk that is only a file.
- What `diskutil` cannot do, the app cannot do. It sets no partition numbers, so the start of Beonux has to find its parts in another way. That is not solved yet.
- The answers of `diskutil` are read as if a stranger had written them.
