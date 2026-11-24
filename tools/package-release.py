#!/usr/bin/env python3
"""Package the RG52 emulator and EmuELEC Ports installer."""
import argparse
import hashlib
from pathlib import Path
import tarfile
import zipfile

VERSION = "v0.1.1"
root = Path(__file__).resolve().parents[1]
port = root / "port"
release = root / "release"
package = "ports/hakux-rg52-install"
runtime = port / "package"
archive_name = f"hakux-rg52-mini-{VERSION}.zip"
launcher = "ports_scripts/Install hakuX RG52 Mini.sh"

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--binary", type=Path, default=port / "dist" / "hakux-rg52.aarch64",
                    help="Use an existing RG52 binary for an installer-only release.")
args = parser.parse_args()
if not args.binary.is_file():
    raise SystemExit("Run bash port/build.sh before packaging the release.")

payload = {
    "install.sh": ((runtime / "install.sh").read_bytes(), 0o755),
    "SOURCE.txt": (("Matching GPL source and build instructions:\n"
                   f"https://github.com/ToastedFrog2/hakux-rg52-mini/tree/{VERSION}\n").encode(), 0o644),
    "payload/hakux-rg52.aarch64": (args.binary.read_bytes(), 0o755),
    "licenses/hakuX-LICENSE": ((root / "LICENSE").read_bytes(), 0o644),
    "licenses/hakuX-COPYING": ((root / "COPYING").read_bytes(), 0o644),
}
for name in ("run.sh", "disc-container.sh", "display-session.sh",
             "hakux-xbox.sh", "configure-xbox.py"):
    payload[f"payload/{name}"] = ((runtime / name).read_bytes(), 0o755)

sources = root / "sources"
with tarfile.open(sources / "hakux-rg52-source.tar.gz") as archive:
    for member in archive:
        if member.isfile() and Path(member.name).parent.as_posix() == "source/licenses":
            payload[f"licenses/{Path(member.name).name}"] = (archive.extractfile(member).read(), 0o644)
for bundle, filename, label in (
    ("sdl2-source.tar.gz", "deps/SDL2/LICENSE.txt", "SDL2-LICENSE.txt"),
    ("libslirp-source.tar.gz", "deps/libslirp/COPYRIGHT", "libslirp-COPYRIGHT"),
    ("dependencies.tar.gz", "deps/Vulkan-Headers/LICENSES/", "Vulkan-Headers-"),
):
    with tarfile.open(sources / bundle) as archive:
        for member in archive:
            if member.isfile() and (member.name == filename
                                    or (filename.endswith("/") and member.name.startswith(filename))):
                name = label + Path(member.name).name if filename.endswith("/") else label
                payload[f"licenses/{name}"] = (archive.extractfile(member).read(), 0o644)

sums = "".join(f"{hashlib.sha256(data).hexdigest()}  {name}\n"
               for name, (data, _) in sorted(payload.items()))
payload["SHA256SUMS"] = (sums.encode(), 0o644)
entries = {f"{package}/{name}": value for name, value in payload.items()}
entries[launcher] = ((runtime / "install-from-ports.sh").read_bytes(), 0o755)
entries["START-HERE.txt"] = ((root / "START-HERE.txt").read_bytes(), 0o644)
entries["INSTALL.md"] = ((root / "docs" / "INSTALL.md").read_bytes(), 0o644)

release.mkdir(exist_ok=True)
output = release / archive_name
with zipfile.ZipFile(output, "w") as zip_file:
    for name, (data, mode) in sorted(entries.items()):
        info = zipfile.ZipInfo(name)
        info.create_system = 3
        info.external_attr = (0o100000 | mode) << 16
        zip_file.writestr(info, data, compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)

digest = hashlib.sha256(output.read_bytes()).hexdigest()
(release / "SHA256SUMS").write_text(f"{digest}  {output.name}\n")
print(f"Packaged {output.name} ({output.stat().st_size:,} bytes)")
