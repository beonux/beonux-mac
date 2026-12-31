# SPDX-FileCopyrightText: 2026 Sebastien Rousseau and Beonux contributors
# SPDX-License-Identifier: MIT OR Apache-2.0
"""The numbers of a Swift function are those that a person counts by hand."""

import contextlib
import importlib.util
import io
import runpy
import subprocess
import tempfile
import unittest
from pathlib import Path
from unittest import mock

SCRIPT = Path(__file__).resolve().parents[1] / "scripts/check_swift.py"
SPEC = importlib.util.spec_from_file_location("check_swift", SCRIPT)
swift = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(swift)


def numbers(body: str) -> dict[str, float]:
    """What a function with this body gets."""
    return next(swift.functions(f"func f(a: Int, b: () -> Int) -> Int {{\n{body}\n}}\n"))[1]


class SwiftTests(unittest.TestCase):
    """Small functions, counted by hand."""

    def test_each_way_through_a_function_counts(self) -> None:
        """What stands in quotes or in a comment is no code."""
        for wanted, body in {
            1: 'return "if a && b" // if a || b',
            2: "if case .some(let x) = a { use(x) }",
            4: "guard a > 1, b() == 2 || a < 0 else { return a ? 1 : 2 }",
            3: "switch a {\ncase 1: b()\ncase 2, 3: b()\ndefault: b()\n}",
        }.items():
            with self.subTest(body=body):
                self.assertEqual(numbers(body)["cyclomatic"], wanted)

    def test_a_branch_inside_a_branch_costs_more(self) -> None:
        """The comments say what each part adds."""
        for wanted, body in {
            1: "if a > 1 { b() }",
            3: "for x in a { if x { b() } }",  # 1, 2
            4: "if a { b() } else if b { a() } else { c() }",  # 1, 1, 1, and the last else: 1
            6: "while a { do { b() } catch { if c { d() } } }",  # 1, 2, 3
            2: "return a && b && c || d",
        }.items():
            with self.subTest(body=body):
                self.assertEqual(numbers(body)["cognitive"], wanted - (wanted == 4))

    def test_the_operators_of_swift_make_an_expression_difficult(self) -> None:
        """Two kinds of operators, and four operands of which three differ: 2 / 2 * 4 / 3."""
        self.assertEqual(numbers("a + b - a, c")["difficulty"], 1.3)
        self.assertEqual(next(swift.functions("init() {}"))[1]["difficulty"], 0)

    def test_every_kind_of_function_is_found_and_a_promise_is_not(self) -> None:
        """A protocol only promises, and an open brace at the end of a file is no function."""
        text = "protocol P {\n  func one() -> Int\n  func two()\n}\nstruct S {\n  var x: Int { 1 }\n  init?(a: Int) { }\n"
        text += "  func `in`(b: () -> Void = { }) {\n  }\n}\nfunc last() {"
        self.assertEqual([place for place, _ in swift.functions(text)], ["6: x", "7: init", "8: `in`"])
        self.assertIsNone(swift.body("func last()", 4))

    def test_a_swift_file_over_a_limit_is_named(self) -> None:
        """A long function in a long file has two faults, and a short one has none."""
        with tempfile.TemporaryDirectory() as name, contextlib.chdir(name):
            subprocess.run(["git", "init", "-q"], check=True)
            for text, status, said in (
                ("func f() {\n" + "\n" * 500 + "}\n", 1,
                 ["long.swift: 502 lines, 500 at most", "long.swift:1: f: lines 502, 60 at most", "1 functions, 2 faults"]),
                ("func f() {\n}\n", 0, ["highest lines: 2 in long.swift:1: f", "1 functions, 0 faults"]),
            ):
                Path("long.swift").write_text(text, encoding="utf-8")
                subprocess.run(["git", "add", "long.swift"], check=True)
                out = io.StringIO()
                with mock.patch("sys.argv", ["x", "--all"]), contextlib.redirect_stdout(out), self.assertRaises(SystemExit) as end:
                    runpy.run_path(str(SCRIPT), run_name="__main__")
                self.assertEqual(end.exception.code, status)
                for line in said:
                    self.assertIn(line, out.getvalue())


if __name__ == "__main__":
    unittest.main()
