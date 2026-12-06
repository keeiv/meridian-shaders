"""Name check, run by CI (see CONTRIBUTING.md). Prints every problem and exits 1 if any.

The parts of the pack only meet by name, and a name spelled two ways still loads: the game says nothing and
the picture is quietly wrong. So:
  - the entry files under shaders/world* are exactly what scripts/make_entries.py writes, no more and no fewer;
  - every #include names a file that exists;
  - every option in shaders/lib/settings.glsl is on the screen in shaders.properties and the other way round, and
    every slider is an option with a list of values;
  - every option has a name in every language file, and the language files hold the same keys;
  - every block class in block.properties has its ID_ number in settings.glsl and the other way round.

And what players and other mods depend on stays put (scripts/locked-names.json): option names (a player's saved
settings are kept under them), the numbers of the block classes (a mod that tells the pack about its own blocks
uses them), the entry files and the dimension folders. A locked name may not disappear or change; anything new is
added. When a change is truly meant, run
    python scripts/check_names.py --update
and commit locked-names.json with it: the diff shows exactly what moved.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

from make_entries import entries

ROOT = Path(__file__).resolve().parent.parent
SHADERS = ROOT / "shaders"
LOCK = Path(__file__).with_name("locked-names.json")
# options Iris keeps itself: on the screen, but never a #define of the pack's
BUILT_IN = {"shadowMapResolution", "shadowDistance"}


def read(path: Path) -> str:
    """A text file's content, line ends made plain."""
    return path.read_text(encoding="utf-8").replace("\r\n", "\n")


def properties(path: Path) -> dict[str, str]:
    """The key=value pairs of a properties file, continued lines joined."""
    found = {}
    joined = re.sub(r"\\\n\s*", "", read(path))
    for line in joined.split("\n"):
        if line.strip() and not line.lstrip().startswith("#") and "=" in line:
            key, _, value = line.partition("=")
            found[key.strip()] = value.strip()
    return found


def options() -> dict[str, bool]:
    """Every option in settings.glsl: its name, and whether it has a list of values (a slider) or is on/off."""
    found = {}
    for line in read(SHADERS / "lib" / "settings.glsl").split("\n"):
        valued = re.match(r"#define (\w+) \S+ // \[", line)
        switch = re.match(r"(?://)?#define ([A-Z_]+)$", line)
        constant = re.match(r"const \w+ (\w+) = [^;]+; // \[", line)
        if valued:
            found[valued.group(1)] = True
        elif constant:
            found[constant.group(1)] = True
        elif switch:
            found[switch.group(1)] = False
    return found


def block_ids() -> dict[str, str]:
    """The ID_ numbers settings.glsl gives the block classes, by number."""
    return {number: name for name, number in re.findall(r"#define (ID_\w+) (\d+)", read(SHADERS / "lib" / "settings.glsl"))}


def check_entries(problems: list[str]) -> None:
    """The entry files on disk against what the table says."""
    wanted = entries()
    on_disk = {path.relative_to(SHADERS).as_posix() for path in SHADERS.glob("world*/*") if path.is_file()}
    for name in sorted(set(wanted) - on_disk):
        problems.append(f"shaders/{name}: missing. scripts/make_entries.py says it should be there; run it, and the game "
                        "will stop drawing this part the way it did before the pack existed.")
    for name in sorted(on_disk - set(wanted)):
        problems.append(f"shaders/{name}: not in the table of scripts/make_entries.py. An entry nobody generates is an entry "
                        "nobody will remember to change. Add it to the table or delete it.")
    for name in sorted(set(wanted) & on_disk):
        if read(SHADERS / name) != wanted[name]:
            problems.append(f"shaders/{name}: edited by hand, or the table changed and nobody ran the script. Entries are "
                            "written by scripts/make_entries.py; run it and commit what it writes.")


def check_includes(problems: list[str]) -> None:
    """Every #include resolves."""
    for path in sorted(SHADERS.rglob("*")):
        if path.suffix not in {".glsl", ".vsh", ".fsh"}:
            continue
        for number, line in enumerate(read(path).split("\n"), 1):
            match = re.match(r'\s*#include "([^"]+)"', line)
            if match and not (SHADERS / match.group(1).lstrip("/")).is_file():
                problems.append(f"{path.relative_to(ROOT).as_posix()}:{number}: includes \"{match.group(1)}\", which is not a "
                                "file. The compiler would have mentioned it too, only later and to a player.")


def check_options(problems: list[str]) -> set[str]:
    """Options, the settings screen, the sliders and the language files agree. Returns the option names."""
    found = options()
    shown = properties(SHADERS / "shaders.properties")
    screen = [name for name in shown.get("screen", "").split() if name != "<empty>"]
    sliders = shown.get("sliders", "").split()
    for name in screen:
        if name not in found:
            problems.append(f"shaders/shaders.properties: the screen lists {name}, which settings.glsl does not define. "
                            "It will show as nothing. Define it or take it off the screen.")
    for name in found:
        if name not in screen:
            problems.append(f"shaders/lib/settings.glsl: {name} is an option nobody can reach: it is not on the screen in "
                            "shaders.properties. An option without a switch is a constant with ambitions.")
    for name in sliders:
        if not found.get(name, False):
            problems.append(f"shaders/shaders.properties: {name} is listed as a slider but has no list of values in "
                            "settings.glsl. A slider needs somewhere to slide.")
    for name, valued in found.items():
        if valued and name not in sliders:
            problems.append(f"shaders/shaders.properties: {name} has a list of values but is not among the sliders, so it "
                            "shows as a button to click through. Add it to `sliders`.")
    languages = {path.name: properties(path) for path in sorted((SHADERS / "lang").glob("*.lang"))}
    if "en_us.lang" not in languages:
        problems.append("shaders/lang/en_us.lang: missing. It is the language every other one falls back to.")
    every = set().union(*(set(keys) for keys in languages.values())) if languages else set()
    for file, keys in languages.items():
        for name in found:
            if f"option.{name}" not in keys:
                problems.append(f"shaders/lang/{file}: no option.{name}. The player would be shown '{name}' instead, which is "
                                "a name for the code, not for them.")
        for key in sorted(every - set(keys)):
            problems.append(f"shaders/lang/{file}: no {key}, which another language file has. Every language says the same "
                            "things here; write this one too.")
        for key in keys:
            name = key.split(".")[1] if key.count(".") >= 1 else key
            if key.startswith("option.") and name not in found:
                problems.append(f"shaders/lang/{file}: {key} names an option that does not exist. Words for nothing; remove "
                                "them or bring the option back.")
    return set(found) - BUILT_IN


def check_blocks(problems: list[str]) -> dict[str, str]:
    """block.properties and the ID_ numbers agree. Returns number -> name."""
    ids = block_ids()
    classes = {key.split(".")[1] for key in properties(SHADERS / "block.properties") if key.startswith("block.")}
    for number in sorted(classes - set(ids)):
        problems.append(f"shaders/block.properties: block.{number} has no ID_ number in settings.glsl, so no program can "
                        "ask for it. Give it one or drop the class.")
    for number in sorted(set(ids) - classes):
        problems.append(f"shaders/lib/settings.glsl: {ids[number]} is {number}, but block.properties has no block.{number}. "
                        "The programs would wait for blocks that never come.")
    return ids


def locked_now(option_names: set[str], ids: dict[str, str]) -> dict[str, list[str]]:
    """Everything the lock holds, as it stands in the files now."""
    return {
        "options": sorted(option_names),
        "block_classes": sorted(f"{number} {name}" for number, name in ids.items()),
        "entries": sorted(entries()),
        "dimensions": sorted(properties(SHADERS / "dimension.properties")),
    }


def check_lock(now: dict[str, list[str]], problems: list[str]) -> None:
    """Nothing locked has gone or changed, and nothing new is unrecorded."""
    if not LOCK.is_file():
        problems.append("scripts/locked-names.json: missing. Run python scripts/check_names.py --update and commit it.")
        return
    locked = json.loads(read(LOCK))
    for group, names in now.items():
        was = set(locked.get(group, []))
        for name in sorted(was - set(names)):
            problems.append(f"scripts/locked-names.json: {group} had '{name}', and it is gone or renamed. Players' settings "
                            "and other mods know it by that name. If this is truly meant, run --update and let the diff "
                            "say so.")
        for name in sorted(set(names) - was):
            problems.append(f"scripts/locked-names.json: '{name}' is new in {group} and not recorded. Run "
                            "python scripts/check_names.py --update and commit the lock with the change.")


def main() -> int:
    """Checks the names and reports what breaks the rules; with --update, rewrites the lock instead of checking it."""
    problems: list[str] = []
    check_entries(problems)
    check_includes(problems)
    option_names = check_options(problems)
    ids = check_blocks(problems)
    now = locked_now(option_names, ids)
    if "--update" in sys.argv[1:]:
        LOCK.write_text(json.dumps(now, indent=2, ensure_ascii=False) + "\n", encoding="utf-8", newline="\n")
        print("locked-names.json rewritten")
    else:
        check_lock(now, problems)
    for problem in problems:
        print(problem)
    if not problems:
        print("names: ok")
        return 0
    print(f"\n{len(problems)} name problem{'' if len(problems) == 1 else 's'}, each with its place above.")
    return 1


if __name__ == "__main__":
    sys.exit(main())
