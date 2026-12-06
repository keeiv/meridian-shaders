"""Packs the shaders into a zip that goes straight into the game's shaderpacks folder.

    python scripts/pack.py [version]

The version defaults to the one in the VERSION file. The zip holds the shaders folder, the licence and the
notice, in a fixed order and with fixed times, so the same commit always packs to the same bytes.
"""

from __future__ import annotations

import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
# every file is stamped with the same moment: the pack's content, not the hour it was packed, decides its bytes
STAMP = (2026, 1, 1, 0, 0, 0)


def main() -> None:
    """Writes dist/Meridian-<version>.zip and prints where it is."""
    version = (ROOT / "VERSION").read_text(encoding="utf-8").strip()
    if len(sys.argv) > 1:
        version = sys.argv[1].removeprefix("v")
    out = ROOT / "dist"
    out.mkdir(exist_ok=True)
    target = out / f"Meridian-{version}.zip"
    files = sorted(path for path in (ROOT / "shaders").rglob("*") if path.is_file())
    files += [ROOT / "LICENSE", ROOT / "NOTICE"]
    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED) as pack:
        for path in files:
            entry = zipfile.ZipInfo(path.relative_to(ROOT).as_posix(), STAMP)
            entry.compress_type = zipfile.ZIP_DEFLATED
            entry.external_attr = 0o644 << 16
            pack.writestr(entry, path.read_bytes().replace(b"\r\n", b"\n"))
    print(target.relative_to(ROOT).as_posix())


if __name__ == "__main__":
    main()
