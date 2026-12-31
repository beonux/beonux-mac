#!/usr/bin/env bash
# SPDX-License-Identifier: MIT OR Apache-2.0
# Runs every test and fails if a line of the core is reached by none.
set -euo pipefail
cd "$(dirname "$0")/.."

# The tests take a minute, and a quarter of an hour on GitHub's Mac with Intel, which has more patience in ci.yml.
# After that they hang: this says where, and stops the programs that they started.
watch() {
  sleep "${BEONUX_PATIENCE:-360}"
  echo "The tests hang. What runs, and where they wait:"
  ps -axo pid,ppid,etime,command | grep -E 'hdiutil|diskutil|gzip|swiftpm|xctest' | grep -v grep || true
  local tests
  tests=$(pgrep -f 'swiftpm-testing-helper|xctest' | tail -1) || return 0
  sample "$tests" 2 -mayDie 2>/dev/null | grep -E 'Beside|Process|read|wait|Thread_' | head -60 || true
  kill "$tests"
}
watch &
watcher=$!
trap 'pkill -P "$watcher" 2>/dev/null || true; kill "$watcher" 2>/dev/null || true' EXIT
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
