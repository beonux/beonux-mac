#!/usr/bin/env bash
# SPDX-License-Identifier: MIT OR Apache-2.0
# Runs every test and fails if a line of the core is reached by none.
set -euo pipefail
cd "$(dirname "$0")/.."
swift test --enable-code-coverage
python3 - "$(swift test --show-codecov-path)" <<'PY'
import json
import sys

missed = 0
for file in json.load(open(sys.argv[1], encoding="utf-8"))["data"][0]["files"]:
    if "/Sources/Beside/" not in file["filename"]:
        continue
    lines = file["summary"]["lines"]
    missed += lines["count"] - lines["covered"]
    places = sorted({part[0] for part in file["segments"] if part[2] == 0 and part[3]})
    print(f"{file['filename'].split('/Sources/')[1]}: {lines['percent']:.1f}% of {lines['count']} lines", places or "")
sys.exit(f"{missed} lines are reached by no test" if missed else 0)
PY
