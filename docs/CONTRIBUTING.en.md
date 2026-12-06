<div align="center">

**EN** | [繁中](../CONTRIBUTING.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/logo/meridian-mark-light-512.png">
  <img src="../assets/logo/meridian-mark-512.png" alt="" width="64">
</picture>

</div>

# Contributing

Meridian welcomes bug fixes, changes to the picture, compatibility fixes and documentation. Contributors use forks and pull requests; maintainers merge through pull requests too, and nothing is pushed to `main` directly.

Code follows the **[Mistinn Code Style](CODE_STYLE.en.md)**: tab indentation, comments in British English, line comments that are fragments without a full stop, and the rules for shaders (GLSL). Meridian is not a Mistinn project, but it takes the same style as its own; this guide only covers what is Meridian's.

## Scope

Small fixes, slight changes to numbers and documentation can go straight to a pull request. These need an issue first that explains the purpose and what stays compatible:

- A change to the direction of the picture as a whole (the layers of mist, where warm and cold fall, the grade).
- A new stage, a new buffer, or an effect with a clear cost in frames.
- A change to option names, the numbers of the block classes or the entry files (players' saved settings and other mods talk to the pack by these names).
- A higher minimum (OpenGL version, Iris version).

## Before you start

- **Check the issues first.** Before building an effect, see whether someone has already said they are doing it in an issue, and whether a pull request for it has already been merged. If someone is on it, talk it over in that issue instead of doing it twice.
- **Bugs start as issues.** Open an issue with steps to reproduce (see [Reporting problems](#reporting-problems)). A fix sent as a pull request with no issue is not turned away, but it is looked at later.
- **Report typos in an issue.** Typos, punctuation and small wording slips go in an issue and the team fixes them together.

## Know the picture first

The code here is written after a picture. Names like `mistAmount`, `lampColour`, `farColour`, `sickle` and `swell` each stand for something in it. Reading only the code, it is easy to make a change that is correct as code and wrong in the picture: a night bright enough to see every block, or a sun that is a sharp bright disc.

So before changing how things look, keep these in mind:

- **Only the lamps are warm.** The whole picture is a cool slate and teal; warmth is kept for lamps, fire and the low sun. A new effect brings in no other saturated colour.
- **Far things stand in layers.** The mist is thickest on the water; what is far turns to a silhouette before it joins the sky. Anything that makes the distance crisp works against the picture.
- **The light is soft.** The sun is behind mist, a shadow's edge is soft, and light on water is a long level line, not a scatter of sparkles.
- **Dark is not black.** A cave and a night still keep a breath of slate blue, enough to read a shape by.

When you make a change:

- New functions and variables keep the words of the picture, not neutral ones (do not turn `mist` into `fogFactor`, or `lampColour` into `blockLightColor`).
- A number that shapes the mood has a line beside it saying what it means in the picture.
- When unsure whether a change belongs in the picture, open an issue with screenshots from before and after, and ask.

| Word in the code | What it is in the picture |
| --- | --- |
| mist | the mist: the layer of air thickest on the water and thinner above |
| far / `farColour` | the colour of what is very far away, which is the colour of the mist and of the horizon |
| lamp | the light of lamps and fire, the only warm colour there is |
| glow | the halo a light throws into the mist |
| hour | how much of day, of the low sun of dawn and dusk, and of night there is |
| sickle | the moon, a thin hook |
| swell | the calm rise and fall of the water |
| streak | the line a low sun or moon draws across the water |
| press | pressing light into what a screen can show |
| grade / grain | the slate and teal colouring; the grain |
| fit | what is done for one mod's blocks (for now, Mistinn: Exile) |

## Using AI tools

**AI-assisted code is allowed.** On these terms:

- **Declare it.** Tick used or not used under "AI assistance" in the pull request description. An outside contributor's pull request with neither ticked does not pass CI.
- **AI is not a co-author.** Co-author trailers on commits may not name an AI tool. CI checks that every co-author is a person's GitHub account: name them by their GitHub noreply address (`ID+login@users.noreply.github.com`).
- **You are responsible.** Nobody asks you to understand every line a tool wrote, but what you send is yours: if it breaks something or does harm, that falls to the person who sent it.

One thing tools do readily is write out, whole, code they have seen in another shader pack. Check where every part came from before you send it (see the next section).

Comments are written for whoever maintains the code next: say why it does what it does, and leave out conversations with tools and the history of the change.

## No borrowed shaders

> [!CAUTION]
> **No code or texture copied or adapted from another shader pack is accepted.**

- Many packs' licences allow neither redistribution nor modification; and where one seems to allow it, Meridian still does not take it. The writing and the picture are the pack's own.
- Published mathematics and methods (mist that thins exponentially with height, rebuilding a position from depth, the usual tone curves) may be implemented in your own writing; name the article or paper in the pull request.
- Textures (noise, lookup tables) are made by a script or drawn by hand; files of unknown origin are not accepted.

## Setting up

You need Python 3, Minecraft: Java Edition 26.3 and Iris 1.12 or newer; the compile check also needs [glslang](https://github.com/KhronosGroup/glslang).

```powershell
git clone https://github.com/keeiv/meridian-shaders.git
```

Put the cloned folder (with `shaders/` inside it) straight into the game's `shaderpacks`, or make a link to it there, and it can be picked in the game; press `R` to reload after a change. When a shader is wrong Iris says so in chat, and the full error is in `logs/latest.log`.

The entry files under `shaders/world*/` are written by `scripts/make_entries.py` and are not edited by hand: to add or change an entry, change the table in the script and run it again.

### Editor settings

The repository carries editor settings, so opening it is enough to write the way the checks expect:

- `.editorconfig`: tabs for shaders, shown four wide, at most 140 columns; spaces for JSON, YAML, Markdown and Python. A newline at the end of a file, no spaces at the end of a line.
- `.vscode/`: opening the folder suggests the EditorConfig, GLSL syntax and Python extensions, and treats `.vsh` and `.fsh` as GLSL.
- `.gitattributes`: text is stored with LF and checked out the way each system likes; pictures are never treated as text.

There is no `.clang-format`: it does not know the rules here, and what it formats is turned away by the checks.

## Art

- **Original work only.** The mark, the photographs and any texture may not come from another game, another shader pack or the web.
- **AI-generated art is banned outright.** Images and textures alike.
- **Art made by a script is judged case by case.** Pixel art placed cell by cell by a script, or a generated noise texture, is taken or not by the team on how it looks.
- The README's photographs are taken in the game under this pack, unedited and not composited. When replacing one, use the same world and say the hour and the weather.
- Commit finished work only (PNG, JPG); the files it was drawn or generated from stay out of the repository.
- **Art from anyone outside the developers and the core team is reviewed by hand.** When a pull request carries art, CI labels it `needs-art-review` and blocks the merge until a team member approves the pull request at its latest commit. Keep "Allow edits by maintainers" ticked. Where the art does not pass, the code is merged as usual and the art is taken out of the pull request.

## Checks

CI runs four checks on every pull request, and three contribution checks; all must pass before a merge. Run them once locally before you send:

```powershell
python scripts/check_style.py
```

```powershell
python scripts/check_names.py
```

```powershell
python scripts/compile.py
```

```powershell
python scripts/pack.py
```

### Code and comment style

The rules are all in the [Mistinn Code Style](CODE_STYLE.en.md); `scripts/check_style.py` checks the part of them a tool can check:

- Text files are UTF-8, end with a newline, have no spaces at the end of a line, no invisible control characters, and never two blank lines in a row.
- Shaders are indented with tabs and stay within 140 columns; Python and YAML use spaces.
- Every hand-written `.glsl` under `shaders/lib` and `shaders/program` opens with a `/** */` saying what the file draws.
- `/* */` is kept for what Iris itself reads (`RENDERTARGETS`, `DRAWBUFFERS`, the buffer format constants).
- A `//` comment has a space after its slashes and no full stop at its end.
- Comments are in British English (colour, behaviour, centre, grey), without first person (we, our, us), and leave no TODO, FIXME, XXX or HACK.
- Every Python script opens with a docstring saying what it checks or makes, and how to run it.

### Names

Checked by `scripts/check_names.py`. The parts of a shader pack only meet by name, and when a name is spelled two ways the game still loads the pack and says nothing; the picture is just quietly wrong. So:

- The entry files under `shaders/world*/` are exactly what `scripts/make_entries.py` writes, no more and no fewer.
- Every `#include` names a file that exists.
- Every option in `settings.glsl` is on the settings screen in `shaders.properties`, and the other way round; every slider has a list of values.
- Every option has a name in every language file, and the language files hold the same keys.
- Every block class in `block.properties` has its `ID_` number in `settings.glsl`, and the other way round.

`scripts/locked-names.json` also locks the names players and other mods depend on: option names (a player's saved settings are kept under them), the numbers of the block classes (a mod that tells the pack about its own blocks uses them), the entry files and the dimension folders. When something is added, or a change is truly meant, run the command below and commit `locked-names.json` with it; the diff shows exactly what moved:

```powershell
python scripts/check_names.py --update
```

### Compiling

`scripts/compile.py` lays each entry out the way Iris reads it (every `#include` replaced by its file, the names Iris defines put in) and gives it to glslang twice: once with every on/off option on, once with them all off. A mistake hidden behind a switch is found here and not on a player's screen.

glslang must be on the PATH, or named by the `GLSLANG` environment variable.

That glslang compiles it does not mean every graphics card will, nor that the picture is right: **when a change touches the picture, look at it in the game**, at least at noon, dusk, night and in rain, and by water, by indoor lamps, in the Nether and in the End, and attach screenshots to the pull request.

### Contribution checks

Every pull request has three more checks (`.github/workflows/contribution.yml`):

- **Art review**: art from anyone outside the developers and the core team needs a team member's approval at the pull request's latest commit.
- **AI disclosure**: an outside contributor ticks one box under "AI assistance" in the pull request description.
- **Co-authors**: every co-author named in a commit message is a person's GitHub account.

An outside pull request with no linked issue is labelled `no-linked-issue` and looked at later; it is not blocked.

### About the check messages

The tone of the CI messages may be more than some people care for.

It is this project's manner and is not going away because someone dislikes it. Every message names the file, the line, what is wrong and how to fix it; what it is dry about is always that line of code, never the person who wrote it. Maintainers get the same sentence.

**If you cannot stand the tone, please do not contribute to this project.** That is not said in anger; the messages will simply not be blurred to make everyone comfortable.

**If you care for this project and think a message is wrong, unclear, or has crossed the line of "about the code", open an issue.** Attach the message and your reasons; where they hold, it is changed.

## Commits and pull requests

Commit messages and pull request titles use a Conventional Commits prefix with a short description in Traditional Chinese:

- `feat:` a new effect or option
- `fix:` a bug fix
- `docs:` documentation
- `style:` formatting
- `refactor:` restructuring
- `test:` changes to the checks
- `ci:` the CI workflows
- `chore:` anything else

Branch names start with the same type (`feat/...`, `fix/...`); a pull request is best as one commit, merged by rebase.

Fill in the pull request template: the problem and the new picture, the related issue, AI assistance, art, and what was verified (checks run, places looked at in the game; only what was really done). Commit only the files the change needs; `dist/` and any key never go in.

## Releasing

Pushing a tag `vX.Y.Z` packs that commit and publishes `Meridian-X.Y.Z.zip` as a GitHub Release with the list of changes since the last one. All four checks run again on the same commit first; if any fails, nothing is published.

1. Set `VERSION` to the version to release, merged into `main` through a pull request.
2. Look the whole picture over once in the game.
3. Tag `main` and push the tag; it must match `VERSION`, or the release fails:

```powershell
git tag v0.1.0
```

```powershell
git push origin v0.1.0
```

## Reporting problems

Open an issue in this repository with:

- The versions of Minecraft, Iris and Meridian, and any other mod that changes the picture.
- The graphics card and its driver version.
- The place, the hour and the weather, and a screenshot.
- `logs/latest.log` (when a shader fails to compile, the error is in it).

## Licence

Meridian is licensed under **AGPL-3.0-only**, by **Keeiv**; the full text is in [LICENSE](../LICENSE) and the copyright notice in [NOTICE](../NOTICE). New contributions take the same licence, and contributors keep their copyright notices.
