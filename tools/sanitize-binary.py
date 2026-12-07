#!/usr/bin/env python3
"""Remove local build-directory names from an existing ELF executable."""
import argparse
from pathlib import Path
import re
import struct

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("input", type=Path)
parser.add_argument("output", type=Path)
args = parser.parse_args()
original = args.input.read_bytes()
if original[:6] != b"\x7fELF\x02\x01":
    raise SystemExit("Expected a little-endian ELF64 executable.")
header = struct.unpack_from("<16sHHIQQQIHHHHHH", original)
offset, entry_size, count, names_index = header[6], header[11], header[12], header[13]
sections = [struct.unpack_from("<IIQQQQIIQQ", original, offset + i * entry_size)
            for i in range(count)]
name_section = sections[names_index]
names = original[name_section[4]:name_section[4] + name_section[5]]
data = bytearray(original)
replacements = 0
for section in sections:
    name = names[section[0]:].split(b"\0", 1)[0]
    if name != b".rodata":
        continue
    start, size = section[4], section[5]
    content = original[start:start + size]
    pattern = rb"/(?:Users|home)/[^\x00\r\n]+?/hakux-rg52(?=/)"
    for match in re.finditer(pattern, content):
        replacement = b"/src/hakux-rg52".ljust(len(match.group()), b"/")
        if len(replacement) != len(match.group()):
            raise SystemExit("Build path is too short for a fixed-length replacement.")
        data[start + match.start():start + match.end()] = replacement
        replacements += 1
for section in sections:
    if section[2] & 4:  # SHF_EXECINSTR
        start, size = section[4], section[5]
        if data[start:start + size] != original[start:start + size]:
            raise SystemExit("Executable code changed.")
if len(data) != len(original):
    raise SystemExit("ELF size changed.")
args.output.parent.mkdir(parents=True, exist_ok=True)
args.output.write_bytes(data)
args.output.chmod(0o755)
print(f"Sanitized {replacements} diagnostic paths; executable sections unchanged.")
