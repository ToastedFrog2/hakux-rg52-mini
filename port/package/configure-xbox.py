#!/usr/bin/env python3
"""Register hakuX with the existing EmulationStation console list."""
from pathlib import Path
import sys
import xml.etree.ElementTree as ET


def text_at(parent, tag, value):
    child = parent.find(tag)
    if child is None:
        child = ET.SubElement(parent, tag)
    child.text = value


def updated_systems(path):
    parser = ET.XMLParser(target=ET.TreeBuilder(insert_comments=True))
    tree = ET.parse(path, parser=parser)
    root = tree.getroot()
    if root.tag != "systemList":
        raise ValueError("Unrecognized EmulationStation systems file")
    xbox = next((entry for entry in root.findall("system")
                 if entry.findtext("name", "").lower() == "xbox"), None)
    if xbox is None:
        xbox = ET.SubElement(root, "system")
        for key, value in {"name": "xbox", "fullname": "Xbox",
                           "manufacturer": "Microsoft", "release": "2001",
                           "hardware": "console", "platform": "xbox", "theme": "xbox"}.items():
            text_at(xbox, key, value)
    extensions = xbox.findtext("extension", "").split()
    for extension in (".iso", ".ISO", ".xiso", ".XISO", ".sqfs", ".SQFS"):
        if extension not in extensions:
            extensions.append(extension)
    text_at(xbox, "path", "/storage/roms/Xbox")
    text_at(xbox, "extension", " ".join(extensions))
    text_at(xbox, "command", "/bin/bash /storage/.config/emulationstation/scripts/hakux-xbox.sh %ROM%")
    emulators = xbox.find("emulators")
    if emulators is None:
        emulators = ET.SubElement(xbox, "emulators")
    emulator = emulators.find("emulator[@name='hakux']")
    if emulator is None:
        emulator = ET.SubElement(emulators, "emulator", name="hakux")
    cores = emulator.find("cores")
    if cores is None:
        cores = ET.SubElement(emulator, "cores")
    core = next((entry for entry in cores.findall("core") if entry.text == "hakux"), None)
    if core is None:
        core = ET.SubElement(cores, "core")
        core.text = "hakux"
    core.set("default", "true")
    ET.indent(tree)
    return tree


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit("Usage: configure-xbox.py ORIGINAL_XML OUTPUT_XML")
    updated_systems(Path(sys.argv[1])).write(sys.argv[2], encoding="utf-8", xml_declaration=True)
