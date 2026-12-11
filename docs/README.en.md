<div align="center">

**EN** | [繁中](../README.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/logo/meridian-mark-light-512.png">
  <img src="../assets/logo/meridian-mark-512.png" alt="" width="128">
</picture>

# Meridian

**A coast under mist, where only the lamps are warm.**

A shader pack for Minecraft: Java Edition (Iris): far things fade into the mist layer by layer,<br>
the whole picture is a cool slate and teal, and the one warm colour is kept for lamps and fire.

[![CI](https://github.com/keeiv/meridian-shaders/actions/workflows/ci.yml/badge.svg)](https://github.com/keeiv/meridian-shaders/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/keeiv/meridian-shaders?label=release)](https://github.com/keeiv/meridian-shaders/releases/latest)
![Minecraft](https://img.shields.io/badge/minecraft-26.3-62B47A)
![Iris](https://img.shields.io/badge/iris-1.12-8A6BBE)
![License](https://img.shields.io/badge/license-AGPL--3.0--only-F99549)

[Download](https://github.com/keeiv/meridian-shaders/releases/latest) ·
[The picture](#the-picture) ·
[Install](#install) ·
[Settings](#settings) ·
[Mistinn: Exile](https://github.com/keeiv/mistinn-exile) ·
[Mistinn: Woodland](https://github.com/keeiv/mistinn-woodland) ·
[Contributing](CONTRIBUTING.en.md)

</div>

> [!NOTE]
> **Meridian is not part of Mistinn: Exile, nor of Mistinn: Woodland.** It is a shader pack of its own and works without those mods; it only carries a fit for each (see [Mistinn: Exile](#mistinn-exile) and [Mistinn: Woodland](#mistinn-woodland)).

![The coast at dusk: mist lies on the water, the far land fades into it, and the lighthouse stands on the shore](images/shore-dusk.jpg)

## Contents

- [The picture](#the-picture)
- [Features](#features)
- [Requirements](#requirements)
- [Install](#install)
- [Settings](#settings)
- [Mistinn: Exile](#mistinn-exile)
- [Mistinn: Woodland](#mistinn-woodland)
- [Packing from source](#packing-from-source)
- [Layout](#layout)
- [Contributing](#contributing)
- [Licence](#licence)

## The picture

A meridian is the line the sun crosses at noon. The pack draws a coast that lives by that line: mist rises off the water in the morning, the noon sun is a pale patch of light behind it, at dusk only the sun's own side of the mist is warm, and after dark there is a thin moon and the lamps in the windows.

<details>
<summary>A house in the rain</summary>

![The inn in the rain: a teal roof, a lamp in the window and one by the door, far trees fading into the mist](images/inn-rain.jpg)

</details>

<details>
<summary>Water at noon</summary>

![The sea under a low sun: one streak of light lying on the water, the far shore only a pale shape](images/water-low-sun.jpg)

</details>

<details>
<summary>After dark</summary>

![The house at night: a deep blue sky, and only the window and the lamp by the door are warm](images/inn-night.jpg)

</details>

## Features

| Part | What it does |
| --- | --- |
| Mist | Mist with height: thickest on the water, thinner above. Far hills turn to silhouettes before they join the sky; in rain the whole of it comes down. |
| Lamps | Lamps, torches and hearths are the only warm colour in the picture: amber, with a halo in the mist that widens as the mist thickens. The wall beside a torch is bright and the far corner of the room is dark; a light held in the hand lights the ground at your feet. |
| Sun and moon | The sun is a pale patch of light behind the mist and, when low, warms only its own side of it; the moon is a thin hook. |
| Shadows | Soft-edged shadows from the sun and the moon. The air is never clear, so a shadow's edge is soft. |
| Water | A calm swell, the sky reflected, and the streak a low sun draws across it; under the surface it is deep teal. |
| Sky | Long level bands of thin cloud drifting slowly, and a few stars at night, fewer towards the mist. |
| Three dimensions | The Overworld, the Nether and the End each have their own air: the Nether's is kept low so embers and lava show through it. |
| Finish | A slate and teal grade, a fine even grain, dark corners. Each can be adjusted or turned off. |

## Requirements

- Minecraft: Java Edition 26.3
- [Iris](https://modrinth.com/mod/iris) 1.12 or newer (Fabric or NeoForge)
- A graphics card with OpenGL 3.3

## Install

1. Download `Meridian-<version>.zip` from [Releases](https://github.com/keeiv/meridian-shaders/releases/latest).
2. Put it in the game folder's `shaderpacks`, still zipped.
3. Pick it under Options → Video Settings → Shader Packs.

With the [Mistinn Launcher](https://github.com/keeiv/mistinn-launcher) there is nothing to install by hand: its Ultra mode sets it up together with Iris.

## Settings

Everything is in the game's shader pack settings, described in English, Traditional and Simplified Chinese, and Japanese.

| Option | What it does | Default |
| --- | --- | --- |
| Mist | How much mist lies over the land. Lower it to see further. | 1.0 |
| Mist depth | How high above the water the mist stays thick. | 34 blocks |
| Water line | The height the mist settles on; only for worlds whose sea is not at 63. | 63 |
| Sun shadows | Shadows cast by the sun and moon. Turning them off is the largest saving. | on |
| Shadow detail, distance, softness | The shadows' resolution, how far they are drawn, how soft their edge is. | 2048, 128 blocks, 1.0 |
| Lamp warmth | How amber the light of lamps and fires is. | 1.0 |
| Lamp glow | The halo a light throws into the mist. | 1.0 |
| Water lines | Long level streaks of light on open water. | on |
| Wet ground | Rain darkens the ground and gives it a little shine; it dries slowly afterwards. | 1.0 |
| Wind in plants | Grass, flowers and leaves sway in the wind, and their shadows sway with them. | on |
| Light under water | Sunlight casts a shifting net of light on the sea floor when you dive. | 1.0 |
| Colour | How far the picture is drawn towards slate and teal; at 0 the colours are the game's own. | 1.0 |
| Grain, dark corners | The two parts of the finish. | 1.0 |
| Fit for Mistinn: Exile | See the next section. | on |
| Fit for Mistinn: Woodland | See [Mistinn: Woodland](#mistinn-woodland). | on |

## Mistinn: Exile

Meridian stands on its own. It is not part of Mistinn: Exile and does not need it.

It does carry a fit for that mod (the "Fit for Mistinn: Exile" setting):

- The mod's lamp stands, facility lamps, crystals and golden bells give light as they should: what glows whole glows whole, and what has only a wick lights only the wick.
- Salt and chalk stay white in the mist, rust and ochre stay red, instead of all washing to one grey.
- The mod's pine needles, grasses and reeds let light through as leaves do.
- The sea its head-on fights are fought on has a light of its own: a late dusk that does not move on, a band of ember left on one side of the horizon, warm light on one side of a body and cold on the other, so both who fight keep their shape; when a lamp dies there it really is darker.

Those blocks are named in `shaders/block.properties`. Without the mod the names match nothing, and the picture is no different.

## Mistinn: Woodland

Mistinn: Woodland is a valley to settle into slowly, the other side of Exile's weight. Meridian carries a fit for it too (the "Fit for Mistinn: Woodland" setting), which gives the valley an air of its own:

![Dusk in the Woodland valley: cottages and the great tree by the fire, a lavender and rose sky, the far pines fading into the mist](images/woodland-dusk.jpg)

![Night in the Woodland valley: paper lamps, mushroom lamps, star lamps and a lamp post lit on the grass, chairs painted red and blue under them, and a paper lantern from beyond the mist hanging in the air](images/woodland-lamps.jpg)

- Sunlight is softer, so shade never presses down; mornings lean lavender, and dusk is rose and lavender.
- Nights are a deep blue, with moonlight and more stars: the way stays visible and nothing goes black, and a little blue is kept under the eaves.
- The valley's lamps are honey, with a slightly wider halo: paper lamps, mushroom lamps, star lamps, stone lanterns, the tea stove and paper walls give light as they should.
- The valley folds away the places not yet reached behind a mist the mod draws itself. Meridian keeps that mist whole: past its end nothing shows, and the edge of the map never shows through.
- Outside the valley's own mist the air keeps only a light haze.

Meridian knows the valley because the mod sets the clouds of its valley and isles at a height of 150.33 blocks, which no other world uses. Outside the valley every one of these changes is zero, and the picture is no different.

## Packing from source

Python 3 is needed. The entry files under `shaders/world*/` are generated; after changing the table in `scripts/make_entries.py`, run it again:

```powershell
python scripts/make_entries.py
```

```powershell
python scripts/pack.py
```

`pack.py` writes a zip to `dist/` that goes straight into `shaderpacks`. While developing, the whole folder (with `shaders/` inside it) can sit in `shaderpacks` as it is; press `R` in the game to reload after a change.

## Layout

```text
shaders/
  lib/           shared functions: settings, the sky and the hour, mist, light, shadows, and knowing the valley of Mistinn: Woodland
  program/       the real work of each stage
    solid.glsl     ground, blocks, creatures, the hand: only writes down what a surface is
    deferred.glsl  lights everything solid at once, paints the sky, lays the mist
    water.glsl     water, ice and stained glass
    simple.glsl    particles, lines, beams, rain and snow: lit where they are drawn
    glowpass.glsl, glowspread.glsl  the lamps' halo
    final.glsl     pressed into what a screen can show; grade, grain, dark corners
    shadow.glsl    the world as the sun sees it, for shadows
    skyparts.glsl  leaves out the game's own sky, keeps what a mod draws into it
  world0/ world-1/ world1/   entries for the Overworld, the Nether and the End (generated)
  world_duel/                entries for the sea of Mistinn: Exile's head-on fights (generated)
  lang/          the words of the settings screen
  block.properties      which blocks are which class
  dimension.properties  which dimension uses which entries
  shaders.properties    Iris's settings and the settings screen
scripts/         checks, the entry generator, the packer
assets/logo/     the mark
docs/            English documents and photographs
```

## Contributing

Bug fixes, changes to the picture, compatibility fixes and documentation are welcome. Read the [contributing guide](CONTRIBUTING.en.md) first; code follows the [Mistinn Code Style](CODE_STYLE.en.md).

> [!IMPORTANT]
> AI-assisted and hand-written contributions are treated alike, but must be declared. **No code or texture copied from another shader pack is accepted**, even where a licence seems to allow it. See [Using AI tools](CONTRIBUTING.en.md#using-ai-tools) and [No borrowed shaders](CONTRIBUTING.en.md#no-borrowed-shaders) in the guide.

## Licence

Copyright (c) 2026 Keeiv.

Meridian is licensed under **AGPL-3.0-only**; the full text is in [LICENSE](../LICENSE) and the copyright notice in [NOTICE](../NOTICE).

Every shader in this pack was written for it; none is taken from another pack. Minecraft is a trademark of Mojang Studios; this project is not affiliated with Mojang or Microsoft.
