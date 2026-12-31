#!/usr/bin/env python3
"""Deterministic SPDX 2.3 JSON SBOM generator for `beonux/beonux-mac`."""

from __future__ import annotations

import hashlib
import json
import subprocess
import sys
from pathlib import Path

SPDX_VERSION = "SPDX-2.3"
SCHEMA_VERSION = "beonux.sbom.v1"
REPO_NAME = "beonux-mac"
NAMESPACE_BASE = "https://beonux.org/spdx"


def list_tracked_files(root: Path) -> list[Path]:
    """The files that Git knows, in order, without links."""
    said = subprocess.run(["git", "-C", str(root), "ls-files", "-z"], capture_output=True, text=True, check=True).stdout
    files = [root / name for name in sorted(filter(None, said.split("\0")))]
    return [file for file in files if file.is_file() and not file.is_symlink()]


def sha256_file(path: Path) -> str:
    """Compute lowercase hexadecimal SHA-256 digest of `path`."""
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def build_spdx_document(root: Path) -> dict[str, object]:
    """Construct a deterministic SPDX 2.3 JSON document for `root`."""
    files = list_tracked_files(root)
    entries: list[dict[str, object]] = []
    agg = hashlib.sha256()
    for idx, fpath in enumerate(files, start=1):
        rel = fpath.relative_to(root).as_posix()
        digest = sha256_file(fpath)
        agg.update(f"{rel}:{digest}\n".encode())
        entries.append(
            {
                "SPDXID": f"SPDXRef-File-{idx}",
                "fileName": rel,
                "checksums": [{"algorithm": "SHA256", "checksumValue": digest}],
            }
        )
    tree_hash = agg.hexdigest()
    return {
        "spdxVersion": SPDX_VERSION,
        "dataLicense": "CC0-1.0",
        "SPDXID": "SPDXRef-DOCUMENT",
        "name": f"beonux-{REPO_NAME}",
        "documentNamespace": f"{NAMESPACE_BASE}/{REPO_NAME}/{tree_hash[:16]}",
        "creationInfo": {
            "created": "2026-01-01T00:00:00Z",
            "creators": ["Tool: beonux-sbom-0.0.1"],
        },
        "beonuxSchema": SCHEMA_VERSION,
        "repository": f"beonux/{REPO_NAME}",
        "fileCount": len(entries),
        "treeSha256": tree_hash,
        "files": entries,
    }


def serialize_spdx(doc: dict[str, object]) -> str:
    """Serialize an SPDX document deterministically."""
    return json.dumps(doc, indent=2, sort_keys=True) + "\n"


if __name__ == "__main__":
    sys.stdout.write(serialize_spdx(build_spdx_document(Path(__file__).resolve().parents[1])))
