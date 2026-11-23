#!/usr/bin/env python3
"""Package the stripped RG52 executable and the SD card installer."""
from pathlib import Path
import hashlib
import zipfile

root = Path(__file__).resolve().parents[1]
port = root / "port"
release = root / "release"
package = "hakuX-RG52-Mini"
archive_name = "hakux-rg52-mini-v0.1.0.zip"
runtime = port / "package"
binary = port / "dist" / "hakux-rg52.aarch64"
if not binary.is_file():
    raise SystemExit("Run bash port/build.sh before packaging the release.")
licenses = port / "source" / "licenses"

entries = {
    "install.sh": ((runtime / "install.sh").read_bytes(), 0o755),
    "INSTALL.md": ((root / "docs" / "INSTALL.md").read_bytes(), 0o644),
    "SOURCE.txt": (b"Matching GPL source and build instructions:\n"
                   b"https://github.com/ToastedFrog2/hakux-rg52-mini/tree/v0.1.0\n", 0o644),
    "payload/hakux-rg52.aarch64": (binary.read_bytes(), 0o755),
}
for name in ("run.sh", "disc-container.sh", "display-session.sh",
             "hakux-xbox.sh", "configure-xbox.py"):
    entries[f"payload/{name}"] = ((runtime / name).read_bytes(), 0o755)
for path in sorted(licenses.iterdir()):
    if path.is_file() and not path.name.startswith("."):
        entries[f"licenses/{path.name}"] = (path.read_bytes(), 0o644)
for name, path in {
    "hakuX-LICENSE": root / "LICENSE",
    "hakuX-COPYING": root / "COPYING",
    "SDL2-LICENSE.txt": port / "deps" / "SDL2" / "LICENSE.txt",
    "libslirp-COPYRIGHT": port / "deps" / "libslirp" / "COPYRIGHT",
}.items():
    entries[f"licenses/{name}"] = (path.read_bytes(), 0o644)
for path in sorted((port/"deps/Vulkan-Headers/LICENSES").iterdir()):
    entries[f"licenses/Vulkan-Headers-{path.name}"] = (path.read_bytes(), 0o644)
sums = "".join(f"{hashlib.sha256(data).hexdigest()}  {name}\n"
               for name, (data, _) in sorted(entries.items()))
entries["SHA256SUMS"] = (sums.encode(), 0o644)
release.mkdir(exist_ok=True)
archive = release / archive_name
with zipfile.ZipFile(archive, "w") as z:
    for name, (data, mode) in sorted(entries.items()):
        info = zipfile.ZipInfo(f"{package}/{name}")
        info.create_system = 3
        info.external_attr = (0o100000 | mode) << 16
        z.writestr(info, data, compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)

digest = hashlib.sha256(archive.read_bytes()).hexdigest()
(release / "SHA256SUMS").write_text(f"{digest}  {archive.name}\n")
print(f"Packaged {archive.name} ({archive.stat().st_size:,} bytes)")
