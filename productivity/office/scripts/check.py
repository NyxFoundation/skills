"""Check the structure and visible text of OOXML deliverables without editing them."""
import re
import sys
from pathlib import Path
from xml.etree import ElementTree as ET
from zipfile import ZipFile

PARTS = {".docx": "word/document.xml", ".pptx": "ppt/presentation.xml", ".xlsx": "xl/workbook.xml"}


def check(path):
    with ZipFile(path) as package:
        damaged = package.testzip()
        if damaged:
            raise ValueError(f"CRC failure in {damaged}")
        package.getinfo(PARTS[path.suffix.lower()])
        package.getinfo("[Content_Types].xml")
        for name in package.namelist():
            if not name.endswith((".xml", ".rels")):
                continue
            root = ET.fromstring(package.read(name))
            if name.startswith("xl/worksheets/"):
                errors = [c.get("r") for c in root.findall(".//{*}c[@t='e']")]
                if errors:
                    raise ValueError(f"{name}: error cells {errors}")
            for p in root.iter():
                if p.tag.rsplit("}", 1)[-1] in ("p", "si", "is", "f"):
                    if re.search(r"\{\{[^{}]+\}\}|!\[FIG:|#REF!", "".join(p.itertext())):
                        raise ValueError(f"{name}: unresolved marker or reference")


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit("Usage: check.py FILE.docx|FILE.pptx|FILE.xlsx [...]")
    for arg in sys.argv[1:]:
        check(Path(arg))
        print(f"OK {arg}")
