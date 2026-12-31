#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau and Beonux contributors
# SPDX-License-Identifier: MIT OR Apache-2.0

# Measure the two steps that take the time of a person: checking a file, and writing it with reading it back. The
# target is a file in the temporary folder, so this says how fast the program is, and nothing about the disk of a Mac.
#
#   scripts/bench.sh [MiB]     256 without a number
set -euo pipefail
cd "$(dirname "$0")/.."
BEONUX_BENCH=${1:-256} swift test --scratch-path .build/bench -c release -Xswiftc -enable-testing --filter BenchTests
