#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau and Beonux contributors
# SPDX-License-Identifier: MIT OR Apache-2.0
"""Hold every Swift function, and every Swift file, to a size that a person can still follow.

    scripts/check_swift.py          every Swift file that Git knows
    scripts/check_swift.py --all    also print the highest numbers

- Cyclomatic complexity, 10 at most: one, and one for each `if`, `guard`, loop, `case`, `catch`, `&&`, `||` and `?:`.
- Cognitive complexity, 15 at most: each branch counts one, and one more for each branch that it stands in. An `else`
  and a row of the same `&&` or `||` count one each.
- Halstead difficulty, 30 at most: half the kinds of operators, times how often each operand comes back on average.
- 60 lines for a function, and 500 for a file.

It reads words and braces, not the whole language. A closure counts for the function that it stands in. Standard
library only, as no program for this comes with macOS.
"""

from __future__ import annotations

import re
import subprocess
import sys
from collections.abc import Iterator
from itertools import pairwise
from pathlib import Path

LIMITS = {"cyclomatic": 10, "cognitive": 15, "difficulty": 30, "lines": 60}
FILE_LINES = 500
SILENT = re.compile(r'""".*?"""|"(?:\\.|[^"\\\n])*"|//[^\n]*|/\*.*?\*/', re.DOTALL)
STARTS = re.compile(r"\b(?:func\s+(`?\w+`?|[^\s\w(]+)|(init|deinit|subscript)\b(?=[?!<(\s])(?<!\.init)|var\s+(\w+)\s*:[^={}\n]*(?=\{))")
TOKEN = re.compile(r"[A-Za-z_]\w*|\d[\w.]*|\"\"|[-+*/%=<>!&|^~?.]+|[{}()\[\],:;]")
BRANCHES = {"if", "guard", "for", "while", "repeat", "catch", "switch"}
JOINS = {"&&", "||"}


def quiet(text: str) -> str:
    """The code without words in quotes and comments, line by line as before."""
    return SILENT.sub(lambda part: '""' * part[0].startswith('"') + "\n" * part[0].count("\n"), text)


def body(code: str, start: int) -> tuple[int, int] | None:
    """Where the braces of a function begin and end. One without them is only a promise."""
    depth, first = 0, None
    for place, mark in enumerate(code[start:], start):
        depth += {"(": 1, ")": -1, "{": 1, "}": -1}.get(mark, 0)
        if mark == "{" and depth == 1 and first is None:
            first = place
        if first is None and (depth < 0 or (depth == 0 and STARTS.match(code, place))):
            return None
        if first is not None and depth == 0:
            return first, place + 1
    return None


def cyclomatic(words: list[str]) -> int:
    """The number of ways through."""
    ways = {"if", "guard", "for", "while", "catch", "case", "?", *JOINS}
    # `if case` and `guard case` are one way, and `else if` has its own `if`.
    return 1 + sum(word in ways and not (word == "case" and before in {"if", "guard", "for", ",", "while"}) for before, word in pairwise(["", *words]))


def cognitive(words: list[str]) -> int:
    """What the branches cost, the inner ones more."""
    score, open_, coming, join = 0, [], False, ""
    for before, word in pairwise(["", *words]):
        level = sum(open_)
        if word in BRANCHES:
            score += 0 if before == "else" else 1 + level
            coming = True
        elif word == "?":
            score += 1 + level
        elif word == "else":
            score, coming = score + 1, True
        elif word in JOINS:
            score, join = score + (word != join), word
        elif word == "{":
            open_.append(coming)
            coming, join = False, ""
        elif word == "}" and open_:
            open_.pop()
    return score


def difficulty(words: list[str]) -> float:
    """How hard the expressions are to keep in mind."""
    operators = {word for word in words if re.match(r"[-+*/%=<>!&|^~?]", word)}
    operands = [word for word in words if re.match(r'[\w"]', word) and word not in BRANCHES]
    return round(len(operators) / 2 * len(operands) / len(set(operands)), 1) if operands else 0.0


def functions(text: str) -> Iterator[tuple[str, dict[str, float]]]:
    """Each function with its four numbers."""
    code = quiet(text)
    for start in STARTS.finditer(code):
        if place := body(code, start.end()):
            words = TOKEN.findall(code[place[0] : place[1]])
            line = code.count("\n", 0, start.start()) + 1
            yield (
                f"{line}: {start[1] or start[2] or start[3]}",
                {
                    "cyclomatic": cyclomatic(words),
                    "cognitive": cognitive(words),
                    "difficulty": difficulty(words),
                    "lines": code.count("\n", 0, place[1]) + 2 - line,
                },
            )


def main(*words: str) -> int:
    """Measure every file, and name what is over a limit."""
    said = subprocess.run(["git", "ls-files", "-z", "--", "*.swift"], capture_output=True, text=True, check=True).stdout
    faults, highest, count = [], dict.fromkeys(LIMITS, (0, "")), 0
    for name in filter(None, said.split("\0")):
        text = Path(name).read_text(encoding="utf-8")
        if (length := text.count("\n")) > FILE_LINES:
            faults.append(f"{name}: {length} lines, {FILE_LINES} at most")
        for place, numbers in functions(text):
            count += 1
            for key, number in numbers.items():
                highest[key] = max(highest[key], (number, f"{name}:{place}"))
                if number > LIMITS[key]:
                    faults.append(f"{name}:{place}: {key} {number}, {LIMITS[key]} at most")
    if "--all" in words:
        print("\n".join(f"highest {key}: {number} in {place}" for key, (number, place) in highest.items()))
    print("\n".join([*faults, f"swift: {count} functions, {len(faults)} faults"]))
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main(*sys.argv[1:]))
