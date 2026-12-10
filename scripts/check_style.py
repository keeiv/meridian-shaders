"""Style check, run by CI (see CONTRIBUTING.md). Prints every problem and exits 1 if any.

Every text file (the Mistinn Code Style, CODE_STYLE.md, part one):
  - UTF-8, a newline at its end, no spaces at the end of a line (Markdown may keep them), no control characters,
    never two blank lines in a row (Python keeps its two between functions);
  - shaders are indented with tabs and stay within 140 columns (a tab counts four); Python and YAML use spaces.
Shaders (part six):
  - every hand-written .glsl under shaders/lib and shaders/program opens with a /** */ header saying what it draws;
  - /* */ is otherwise only for what Iris itself reads: RENDERTARGETS, DRAWBUFFERS and the buffer format constants.
Comments everywhere:
  - a line comment has a space after its slashes, and is a fragment: no full stop at its end;
  - British English (colour, behaviour, centre, grey), no first person (we, our, us);
  - no TODO, FIXME, XXX or HACK is left behind.
Python: the file opens with a docstring saying what the script is for.

    python scripts/check_style.py
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TEXT = {".glsl", ".vsh", ".fsh", ".properties", ".lang", ".py", ".md", ".yml", ".yaml", ".json", ".txt", ""}
SKIP = {".git", "dist", "__pycache__", "node_modules"}
WIDTH = 140
LEFTOVER = re.compile(r"\b(TODO|FIXME|XXX|HACK)\b")
# American spellings and the British ones written here; a word in `backticks` is code and left alone
AMERICAN = {
    "color": "colour",
    "colors": "colours",
    "colored": "coloured",
    "behavior": "behaviour",
    "behaviors": "behaviours",
    "center": "centre",
    "centered": "centred",
    "gray": "grey",
    "armor": "armour",
    "favorite": "favourite",
    "flavor": "flavour",
    "neighbor": "neighbour",
    "neighbors": "neighbours",
    "honor": "honour",
    "catalog": "catalogue",
}
AMERICAN_WORD = re.compile(r"\b(" + "|".join(AMERICAN) + r")\b", re.IGNORECASE)
FIRST_PERSON = re.compile(r"\b(we|We|our|Our|ours|us)\b")
CODE_SPAN = re.compile(r"`[^`]*`")
# what Iris reads out of a block comment: these are instructions to it, not notes to a reader
DIRECTIVE = re.compile(r"/\*\s*(RENDERTARGETS|DRAWBUFFERS)\b")


def files() -> list[Path]:
    """Every text file of the repository, generated entries included."""
    found = []
    for path in sorted(ROOT.rglob("*")):
        if path.is_file() and not SKIP.intersection(path.relative_to(ROOT).parts) and path.suffix in TEXT:
            if path.suffix == "" and path.name not in {"LICENSE", "NOTICE", "VERSION", ".editorconfig", ".gitattributes", ".gitignore"}:
                continue
            found.append(path)
    return found


def text_rules(path: Path, raw: bytes, problems: list[str]) -> list[str] | None:
    """The rules every text file keeps. Returns its lines, or nothing when it cannot be read as text."""
    try:
        text = raw.decode("utf-8")
    except UnicodeDecodeError as error:
        problems.append(f"{path}:1: not UTF-8 (byte {error.start}). Every text file here is UTF-8; this one has other ideas.")
        return None
    if path.name == "LICENSE":
        # the licence is kept exactly as its authors wrote it
        return None
    if text and not text.endswith("\n"):
        problems.append(f"{path}:{text.count(chr(10)) + 1}: no newline at the end of the file. Tools that join files will "
                        "glue the next one to this line. End it with one.")
    lines = text.replace("\r\n", "\n").split("\n")
    blank = 0
    for number, line in enumerate(lines, 1):
        if path.suffix != ".md" and line != line.rstrip():
            problems.append(f"{path}:{number}: spaces at the end of the line. Nobody sees them and every diff shows them. Trim it.")
        for char in line:
            if char != "\t" and (ord(char) < 32 or ord(char) == 127):
                problems.append(f"{path}:{number}: a control character (U+{ord(char):04X}) in the line. It reads as nothing here "
                                "and as something else everywhere else. Take it out.")
                break
        blank = blank + 1 if line == "" else 0
        if blank == 2 and number < len(lines) and path.suffix != ".py":
            problems.append(f"{path}:{number}: two blank lines in a row. One is a pause; two is a gap. Keep one.")
    return lines


def indent_rules(path: Path, lines: list[str], problems: list[str]) -> None:
    """Tabs for shaders, spaces for Python and YAML, and the width of a shader line."""
    shader = path.suffix in {".glsl", ".vsh", ".fsh"}
    spaced = path.suffix in {".py", ".yml", ".yaml"}
    for number, line in enumerate(lines, 1):
        lead = line[: len(line) - len(line.lstrip())]
        if shader and " " in lead and not line.lstrip().startswith("*"):
            problems.append(f"{path}:{number}: indented with spaces. Shaders here are indented with tabs, every level of them.")
        if spaced and "\t" in lead:
            problems.append(f"{path}:{number}: indented with a tab. {path.suffix[1:].upper()} is indented with spaces here "
                            "(YAML will not even read a tab).")
        if shader and len(line.expandtabs(4)) > WIDTH:
            problems.append(f"{path}:{number}: {len(line.expandtabs(4))} columns wide; the limit is {WIDTH}. Break the line where "
                            "the thought breaks.")


def comment_rules(path: Path, lines: list[str], problems: list[str]) -> None:
    """The comment rules shared by every language."""
    marker = "#" if path.suffix in {".py", ".yml", ".yaml", ".properties"} else "//"
    for number, line in enumerate(lines, 1):
        stripped = line.strip()
        words = None
        # an option that starts off is written //#define, which is how Iris reads it: code, not a comment
        if marker == "//" and stripped.startswith("//#define "):
            continue
        if stripped.startswith(marker) and not stripped.startswith("#!") and not (marker == "#" and re.match(r"#(define|include|if|ifdef|ifndef|else|elif|endif|version)\b", stripped)):
            body = stripped[len(marker):]
            words = body
            if marker == "//":
                if body and not body.startswith(" ") and not body.startswith("/"):
                    problems.append(f"{path}:{number}: a line comment with no space after its slashes. Give it one: // like this.")
                if body.rstrip().endswith(".") and not body.rstrip().endswith(".."):
                    problems.append(f"{path}:{number}: a line comment ending in a full stop. A // comment is a fragment here, "
                                    "not a sentence; it can stop without one. Sentences go in the file's /** */ header.")
        elif stripped.startswith("*") or stripped.startswith("/*"):
            words = stripped.lstrip("/*")
        if words is None:
            continue
        if LEFTOVER.search(words):
            problems.append(f"{path}:{number}: a TODO, FIXME, XXX or HACK left in a comment. Comments like this tend to outlive "
                            "their authors. Do it now, or open an issue where someone will actually see it.")
        words = CODE_SPAN.sub("", words)
        american = AMERICAN_WORD.search(words)
        if american:
            word = american.group(1)
            problems.append(f"{path}:{number}: '{word}' in a comment. The comments here are written in British English: "
                            f"'{AMERICAN[word.lower()]}'. Code that must say '{word}' goes in `backticks`.")
        person = FIRST_PERSON.search(words)
        if person:
            problems.append(f"{path}:{number}: '{person.group(1)}' in a comment. Nobody here is 'we'; say whose it is (the "
                            "pack's, the player's) or leave the subject out.")


def shader_rules(path: Path, lines: list[str], problems: list[str]) -> None:
    """The header of a hand-written shader file, and what a block comment may be."""
    if not lines or lines[0].strip() != "/**":
        problems.append(f"{path}:1: no /** */ header at the top. Say in a sentence what this file draws; the next reader will "
                        "not guess correctly.")
    header = True
    for number, line in enumerate(lines, 1):
        if header:
            if "*/" in line:
                header = False
            continue
        if "/*" not in line or line.lstrip().startswith("//"):
            continue
        if DIRECTIVE.search(line):
            continue
        following = next((later.strip() for later in lines[number:] if later.strip()), "")
        if line.strip() == "/*" and following.startswith("const "):
            continue
        problems.append(f"{path}:{number}: a /* block comment. Here a block comment is the file's header or an instruction Iris "
                        "reads (RENDERTARGETS, DRAWBUFFERS, buffer formats); a note to a reader is a // line.")


def python_rules(path: Path, lines: list[str], problems: list[str]) -> None:
    """A docstring at the top of every script."""
    if not lines or not lines[0].startswith('"""'):
        problems.append(f"{path}:1: the script does not open with a docstring saying what it checks or makes, and how to run "
                        "it. Every other script here manages it.")


def main() -> int:
    """Checks every text file and reports what breaks the rules."""
    problems: list[str] = []
    for path in files():
        lines = text_rules(path, path.read_bytes(), problems)
        if lines is None:
            continue
        indent_rules(path, lines, problems)
        if path.suffix in {".glsl", ".vsh", ".fsh", ".py", ".yml", ".yaml", ".properties"}:
            comment_rules(path, lines, problems)
        if path.suffix == ".glsl" and path.parent.name in {"lib", "program"}:
            shader_rules(path, lines, problems)
        if path.suffix == ".py":
            python_rules(path, lines, problems)
    for problem in problems:
        print(problem.replace(str(ROOT) + "\\", "").replace(str(ROOT) + "/", ""))
    if not problems:
        print("style: ok")
        return 0
    print(f"\n{len(problems)} style problem{'' if len(problems) == 1 else 's'}, each with its place above.")
    return 1


if __name__ == "__main__":
    sys.exit(main())
