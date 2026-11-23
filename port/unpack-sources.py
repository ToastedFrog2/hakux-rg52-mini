#!/usr/bin/env python3
"""Verify and unpack the bundled source into the port directory."""
import hashlib
import json
from pathlib import Path, PurePosixPath
import shutil
import tarfile
import tempfile

port = Path(__file__).resolve().parent
bundle = port.parent / "sources"
roots = {"source", "deps"}
manifest = json.loads((bundle / "SOURCES.json").read_text())
if any((port / name).exists() for name in roots):
    raise SystemExit("Move existing port/source and port/deps aside before unpacking.")

with tempfile.TemporaryDirectory(dir=port, prefix=".unpack-") as temp:
    output = Path(temp)
    seen = set()
    for entry in manifest["archives"]:
        archive_path = bundle / entry["file"]
        digest = hashlib.sha256(archive_path.read_bytes()).hexdigest()
        if digest != entry["sha256"]:
            raise SystemExit(f"Archive checksum mismatch: {archive_path.name}")
        with tarfile.open(archive_path, "r:gz") as archive:
            for member in archive:
                relative = PurePosixPath(member.name)
                if (relative.is_absolute() or ".." in relative.parts or len(relative.parts) < 2
                        or relative.parts[0] not in roots or relative in seen or not member.isfile()):
                    raise SystemExit(f"Unexpected archive member: {member.name}")
                seen.add(relative)
                path = output / relative
                path.parent.mkdir(parents=True, exist_ok=True)
                with archive.extractfile(member) as src, path.open("xb") as dst:
                    shutil.copyfileobj(src, dst)
                path.chmod(member.mode & 0o777)
    (output / "deps" / "lib").mkdir()
    for name in sorted(roots):
        (output / name).rename(port / name)

print("Verified and unpacked the source and dependencies.")
