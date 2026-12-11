#!/usr/bin/env python3
"""Verify a decrypted backup directory without touching any database."""
import hashlib
import json
import pathlib
import sys

root = pathlib.Path(sys.argv[1]).resolve()
manifest = json.loads((root / "manifest.json").read_text())
if manifest.get("format") != 1:
    raise SystemExit("Unsupported manifest")
expected = set()
for item in manifest["files"]:
    rel = pathlib.PurePosixPath(item["path"])
    if rel.is_absolute() or ".." in rel.parts or str(rel) in expected:
        raise SystemExit("Invalid manifest path")
    expected.add(str(rel))
    p = root.joinpath(*rel.parts)
    if not p.resolve().is_relative_to(root) or p.is_symlink() or not p.is_file():
        raise SystemExit("Missing or unsafe file")
    if p.stat().st_size != item["bytes"]:
        raise SystemExit("File size mismatch")
    with p.open("rb") as f:
        if hashlib.file_digest(f, "sha256").hexdigest() != item["sha256"]:
            raise SystemExit("Checksum mismatch")
if not {"database.dump", "source.tar", "source-commit.txt", "buckets.json"} <= expected:
    raise SystemExit("Required recovery components missing")
actual = {p.relative_to(root).as_posix() for p in root.rglob("*") if p.is_file()}
if actual != expected | {"manifest.json"}:
    raise SystemExit("Unexpected files")
print("Archive integrity verified. Database restoration has NOT been tested.")
