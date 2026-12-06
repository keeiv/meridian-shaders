"""Compiles every entry of the pack with glslang, run by CI (see CONTRIBUTING.md). Exits 1 if any fails.

    python scripts/compile.py

Each entry under shaders/world* is read as Iris reads it (its #include lines replaced by the files they name, and
the names Iris defines for every program laid in) and given to glslang, once with every on/off option on and once
with them all off, so a mistake hidden behind a switch is found here and not on a player's screen. glslang (or
glslangValidator) must be on the PATH, or named by the GLSLANG environment variable.
"""

from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SHADERS = ROOT / "shaders"
INCLUDE = re.compile(r'\s*#include "([^"]+)"')
SWITCH = re.compile(r"^#define (SHADOWS|WATER_LINES|MISTINN_FIT)$", re.MULTILINE)
# what Iris defines for every program before it compiles it: the stages a program may ask which one it is drawing
STAGES = [
    "NONE", "SKY", "SUNSET", "CUSTOM_SKY", "SUN", "MOON", "STARS", "VOID", "TERRAIN_SOLID", "TERRAIN_CUTOUT_MIPPED",
    "TERRAIN_CUTOUT", "ENTITIES", "BLOCK_ENTITIES", "DESTROY", "OUTLINE", "DEBUG", "HAND_SOLID", "TERRAIN_TRANSLUCENT",
    "TRIPWIRE", "PARTICLES", "CLOUDS", "RAIN_SNOW", "WORLD_BORDER", "HAND_TRANSLUCENT",
]
GIVEN = "".join(f"#define MC_RENDER_STAGE_{name} {number}\n" for number, name in enumerate(STAGES))


def flatten(path: Path, switches: bool) -> str:
    """The text of a shader file with every include laid in, and the on/off options as asked."""
    lines = []
    for line in path.read_text(encoding="utf-8").replace("\r\n", "\n").split("\n"):
        match = INCLUDE.match(line)
        if match:
            lines.append(flatten(SHADERS / match.group(1).lstrip("/"), switches))
        else:
            lines.append(line)
    text = "\n".join(lines)
    return text if switches else SWITCH.sub(lambda found: "//#define " + found.group(1), text)


def whole(entry: Path, switches: bool) -> str:
    """An entry as the compiler is given it: Iris's own defines laid in after the version line."""
    version, _, rest = flatten(entry, switches).partition("\n")
    return version + "\n" + GIVEN + rest


def main() -> int:
    """Compiles each entry both ways and prints what the compiler says about the ones that fail."""
    tool = os.environ.get("GLSLANG") or shutil.which("glslangValidator") or shutil.which("glslang")
    if not tool:
        print("glslang is not on the PATH and GLSLANG does not name it. Nothing was compiled, which is not the same as "
              "everything compiling.")
        return 1
    failed = 0
    count = 0
    with tempfile.TemporaryDirectory() as scratch:
        for entry in sorted(SHADERS.glob("world*/*")):
            stage = {".vsh": "vert", ".fsh": "frag"}.get(entry.suffix)
            if stage is None:
                continue
            for switches in (True, False):
                count += 1
                flat = Path(scratch) / f"entry.{stage}"
                flat.write_text(whole(entry, switches), encoding="utf-8", newline="\n")
                result = subprocess.run([tool, "-S", stage, str(flat)], capture_output=True, text=True, check=False)
                if result.returncode != 0:
                    failed += 1
                    name = entry.relative_to(ROOT).as_posix()
                    print(f"{name} ({'options on' if switches else 'options off'}): does not compile. The compiler's own "
                          f"words, with line numbers counted in the flattened file ({len(STAGES)} lines of Iris's defines "
                          "after the first):")
                    print(result.stdout.strip() or result.stderr.strip())
    if failed:
        print(f"\n{failed} of {count} compilations failed. Each is a black screen for somebody.")
        return 1
    print(f"compile: ok ({count} compilations)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
