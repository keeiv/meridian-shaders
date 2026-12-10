"""Writes the entry files Iris looks for, one pair per program and dimension.

    python scripts/make_entries.py

Each entry only says which dimension it is for, whether it is the vertex or the fragment half, and which
file under shaders/program holds the work. Run it again after changing the table below; the name check
(scripts/check_names.py) fails when the files on disk are not what this table says.
"""

from __future__ import annotations

import shutil
from pathlib import Path

SHADERS = Path(__file__).resolve().parent.parent / "shaders"

# entry name -> (program file, extra defines)
PROGRAMS = {
    "gbuffers_terrain": ("solid", ["TERRAIN"]),
    "gbuffers_block": ("solid", []),
    "gbuffers_entities": ("solid", ["ENTITY"]),
    "gbuffers_entities_glowing": ("solid", ["ENTITY"]),
    "gbuffers_hand": ("solid", ["HAND"]),
    "gbuffers_basic": ("simple", ["NO_TEXTURE"]),
    "gbuffers_textured": ("simple", []),
    "gbuffers_textured_lit": ("simple", []),
    "gbuffers_beaconbeam": ("simple", ["GLOWING"]),
    "gbuffers_spidereyes": ("simple", ["GLOWING"]),
    "gbuffers_lightning": ("simple", ["GLOWING", "NO_TEXTURE"]),
    "gbuffers_armor_glint": ("simple", ["GLOWING", "ONLY_COLOUR", "NO_MIST"]),
    "gbuffers_damagedblock": ("simple", ["RAW", "ONLY_COLOUR", "NO_MIST"]),
    "gbuffers_weather": ("simple", ["WEATHER", "ONLY_COLOUR"]),
    "gbuffers_water": ("water", []),
    "gbuffers_hand_water": ("simple", ["ONLY_COLOUR", "NO_MIST"]),
    "gbuffers_entities_translucent": ("simple", ["ENTITY", "ONLY_COLOUR"]),
    "gbuffers_block_translucent": ("simple", ["ONLY_COLOUR"]),
    "gbuffers_skybasic": ("skyparts", []),
    "gbuffers_skytextured": ("skyparts", ["SKY_TEXTURED"]),
    "gbuffers_clouds": ("skyparts", []),
    "shadow": ("shadow", []),
    "deferred": ("occlusion", []),
    "deferred1": ("deferred", []),
    "composite": ("glowpass", []),
    "composite1": ("glowspread", []),
    "final": ("final", []),
}

# folder -> what its programs are told: the kind of place, then anything of its own
DIMENSIONS = {
    "world0": ["OVERWORLD"],
    "world-1": ["NETHER"],
    "world1": ["END"],
    # the sea the head-on fights of Mistinn: Exile are fought on: overworld programs under a late dusk
    "world_duel": ["OVERWORLD", "DUEL"],
}


def entries() -> dict[str, str]:
    """Every entry file the pack should hold, by its path under shaders/, with what it says."""
    found = {}
    for folder, place in DIMENSIONS.items():
        dimension = place[0]
        for entry, (program, defines) in PROGRAMS.items():
            if entry == "shadow" and dimension != "OVERWORLD":
                # only the overworld has a sun to cast shadows
                continue
            for half, suffix in (("VSH", "vsh"), ("FSH", "fsh")):
                lines = ["#version 330 compatibility"] + ["#define " + define for define in place] + ["#define " + half]
                lines += ["#define " + define for define in defines]
                lines.append(f'#include "/program/{program}.glsl"')
                found[f"{folder}/{entry}.{suffix}"] = "\n".join(lines) + "\n"
    return found


def main() -> None:
    """Clears the dimension folders and writes every entry anew."""
    for folder in DIMENSIONS:
        shutil.rmtree(SHADERS / folder, ignore_errors=True)
        (SHADERS / folder).mkdir(parents=True)
    wanted = entries()
    for name, text in wanted.items():
        (SHADERS / name).write_text(text, encoding="utf-8", newline="\n")
    print("wrote", len(wanted), "entries")


if __name__ == "__main__":
    main()
