# SPDX-FileCopyrightText: 2026 Sebastien Rousseau and Beonux contributors
# SPDX-License-Identifier: MIT OR Apache-2.0
"""The files of a release, made on this computer."""

import os
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
NAME = "beonux-mac"


class TestRelease(unittest.TestCase):
    """What scripts/release.sh does with the commit that is checked out."""

    def setUp(self) -> None:
        """A folder for the files."""
        self.root = Path(self.enterContext(tempfile.TemporaryDirectory()))

    def make(self, part: str, folder: str = "dist") -> subprocess.CompletedProcess[str]:
        """Write one part of the release."""
        return subprocess.run(["bash", str(ROOT / "scripts/release.sh"), NAME, part], capture_output=True, text=True,
                              env=os.environ | {"DIST": str(self.root / folder)}, check=False)

    def test_the_checksums_name_the_source_and_both_lists(self) -> None:
        """Three files, and the same commit gives the same archive again."""
        for folder in ("dist", "again"):
            self.make("source", folder)
            said = self.make("sums", folder)
            self.assertEqual(said.returncode, 0, said.stderr)
        sums = (self.root / "dist/SHA256SUMS").read_text()
        names = [line.split()[1] for line in sums.splitlines()]
        self.assertEqual(names, [f"{NAME}-0.0.1.cdx.json", f"{NAME}-0.0.1.spdx.json", f"{NAME}-0.0.1.tar.gz"])
        self.assertEqual(sums, (self.root / "again/SHA256SUMS").read_text())

    def test_the_notes_are_those_of_this_version(self) -> None:
        """The highlights of the changelog beside the checksums. A part that is not there is an error."""
        self.make("source")
        self.make("sums")
        said = self.make("notes")
        self.assertIn("* **", said.stdout, said.stderr)
        self.assertIn(f"  {NAME}-0.0.1.tar.gz\n", said.stdout)
        self.assertEqual(self.make("nothing").returncode, 2)


if __name__ == "__main__":
    unittest.main()
