<div align="center">

[EN](docs/README.en.md) | **繁中**

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/logo/meridian-mark-light-512.png">
  <img src="assets/logo/meridian-mark-512.png" alt="" width="128">
</picture>

# 子午線 Meridian

**霧裡的海岸，只有燈是暖的。**

一套給 Minecraft Java 版（Iris）用的光影：遠處的東西一層一層淡進霧裡，<br>
整個畫面是偏冷的石板灰與青綠，唯一的暖色留給燈和火。

[![CI](https://github.com/keeiv/meridian-shaders/actions/workflows/ci.yml/badge.svg)](https://github.com/keeiv/meridian-shaders/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/keeiv/meridian-shaders?label=release)](https://github.com/keeiv/meridian-shaders/releases/latest)
![Minecraft](https://img.shields.io/badge/minecraft-26.3-62B47A)
![Iris](https://img.shields.io/badge/iris-1.12-8A6BBE)
![License](https://img.shields.io/badge/license-AGPL--3.0--only-F99549)

[下載](https://github.com/keeiv/meridian-shaders/releases/latest) ·
[畫面](#畫面) ·
[安裝](#安裝) ·
[設定](#設定) ·
[霧宿：追放](https://github.com/keeiv/mistinn-exile) ·
[霧宿：森語](https://github.com/keeiv/mistinn-woodland) ·
[貢獻指南](CONTRIBUTING.md)

</div>

> [!NOTE]
> **子午線不屬於《霧宿：追放》，也不屬於《霧宿：森語》。** 它是一套獨立的光影，沒有那些模組也能用；它只是另外為它們做了適配（見[與《霧宿：追放》的關係](#與霧宿追放的關係)、[與《霧宿：森語》的關係](#與霧宿森語的關係)）。

![黃昏的海岸：霧貼著水面，遠處的陸地淡進霧裡，燈塔立在岸邊](docs/images/shore-dusk.jpg)

## 目錄

- [畫面](#畫面)
- [功能一覽](#功能一覽)
- [需要什麼](#需要什麼)
- [安裝](#安裝)
- [設定](#設定)
- [與《霧宿：追放》的關係](#與霧宿追放的關係)
- [與《霧宿：森語》的關係](#與霧宿森語的關係)
- [從原始碼打包](#從原始碼打包)
- [專案結構](#專案結構)
- [參與貢獻](#參與貢獻)
- [授權](#授權)

## 畫面

子午線這個名字，指的是太陽在正午越過的那條線。這套光影想畫的是一片照著這條線過日子的海岸：早上霧從水面升起，正午的太陽是霧後面一塊淡白的光，黃昏只有太陽那一側的霧是暖的，入夜後剩下一彎細月和窗裡的燈。

<details>
<summary>雨天的屋子</summary>

![雨裡的霧宿：屋頂是青綠色的，窗裡和門口各亮著一盞燈，遠處的樹淡進霧裡](docs/images/inn-rain.jpg)

</details>

<details>
<summary>正午的水面</summary>

![太陽低垂的海：一道光躺在水面上，遠處的岸只剩淡淡的影子](docs/images/water-low-sun.jpg)

</details>

<details>
<summary>入夜</summary>

![夜裡的屋子：天空是深藍的，只有窗和門口的燈是暖的](docs/images/inn-night.jpg)

</details>

## 功能一覽

| 範圍 | 做什麼 |
| --- | --- |
| 霧 | 有高度的霧：貼著水面最濃，往上漸薄。遠山先變成剪影，再融進天色；下雨時整片壓下來。 |
| 燈 | 燈、火把與爐火是畫面裡唯一的暖色，偏琥珀色，會在霧裡暈開一圈；霧越濃，暈得越開。火把旁的牆是亮的，房間另一頭的角落是暗的；拿在手上的光源會照亮腳邊。 |
| 太陽與月亮 | 太陽是霧後面一塊淡白的光，低角度時只把自己那一側的霧染暖；月亮是一彎細鉤。 |
| 影子 | 柔邊的日影與月影。空氣不清澈，所以影子的邊緣是軟的。 |
| 水 | 平靜的起伏、天空的倒影，以及低角度的太陽在水面拉出的光帶；水下是深青色的。 |
| 天空 | 長而平的薄雲慢慢飄，夜裡有不多的星星，越靠近霧越少。 |
| 三個維度 | 主世界、地獄與終界各有自己的空氣：地獄的霧壓得低，讓餘燼與岩漿從裡面透出來。 |
| 收尾 | 石板灰與青綠的色調、一層細而均勻的顆粒、暗角。三項都可以調，也可以關。 |

## 需要什麼

- Minecraft Java 版 26.3
- [Iris](https://modrinth.com/mod/iris) 1.12 以上（Fabric 或 NeoForge）
- 支援 OpenGL 3.3 的顯示卡

## 安裝

1. 到 [Releases](https://github.com/keeiv/meridian-shaders/releases/latest) 下載 `Meridian-<版本>.zip`。
2. 把它放進遊戲資料夾的 `shaderpacks`，不用解壓縮。
3. 在遊戲的「選項 → 顯示設定 → 光影包」選它。

用[霧宿啟動器](https://github.com/keeiv/mistinn-launcher)的話不必自己裝：「超高」模式會連同 Iris 一起準備好。

## 設定

每一項都在遊戲的光影設定裡，有繁體中文、簡體中文、日文與英文的說明。

| 選項 | 做什麼 | 預設 |
| --- | --- | --- |
| 霧 | 地上的霧有多濃。調低可以看得更遠。 | 1.0 |
| 霧的厚度 | 霧在水面上方多高之內保持濃厚。 | 34 格 |
| 水面高度 | 霧沉落的高度；只有海面不在 63 的世界才需要改。 | 63 |
| 日影 | 太陽與月亮投下的影子。關掉它最省效能。 | 開 |
| 影子細緻度、距離、柔和度 | 影子的解析度、畫多遠、邊緣多軟。 | 2048、128 格、1.0 |
| 燈火暖度 | 燈與火的光有多偏琥珀色。 | 1.0 |
| 燈暈 | 光在霧裡暈開的範圍。 | 1.0 |
| 水面光紋 | 開闊水面上長而平的光帶。 | 開 |
| 雨後濕地 | 下雨時地面變深、帶一點水光，雨停後慢慢乾。 | 1.0 |
| 植物隨風擺動 | 草、花與樹葉隨風輕擺，影子跟著動。 | 開 |
| 水下光紋 | 潛水時陽光在水底投下晃動的光紋。 | 1.0 |
| 色調 | 畫面往石板灰與青綠靠多少；0 就是遊戲原本的顏色。 | 1.0 |
| 顆粒、暗角 | 收尾的兩項。 | 1.0 |
| 霧宿：追放 適配 | 見下一節。 | 開 |
| 霧宿：森語 適配 | 見〈與《霧宿：森語》的關係〉。 | 開 |

## 與《霧宿：追放》的關係

子午線是獨立的作品，不隸屬《霧宿：追放》，也不需要它。

它另外為那個模組做了適配（設定裡的「霧宿：追放 適配」）：

- 模組的燈架、設施燈、晶體與金鐘照它們該有的樣子發光：整塊會亮的整塊亮，只有燈芯會亮的只亮燈芯。
- 鹽與白堊在霧裡仍然是白的，鏽與赭土仍然是紅的，不會被霧洗成同一種灰。
- 模組的松葉、草與蘆葦像葉子一樣透光。
- 正面交鋒的那片海有自己的光：停在深暮的天，海平線一側留著一道餘燼，暖光打在人的一側、冷光補在另一側，交手的兩個人都看得清輪廓；燈熄了就是真的暗下來。

這些方塊的名字直接寫在 `shaders/block.properties`。沒有安裝模組時，這些名字對不到任何東西，畫面不會有任何不同。

## 與《霧宿：森語》的關係

《霧宿：森語》是一座讓人慢慢住下來的山谷，跟《追放》的重量剛好相反。子午線也為它做了適配（設定裡的「霧宿：森語 適配」），讓山谷有自己的空氣：

![森語山谷的黃昏：營火邊的木屋與大樹，天空是淡紫與玫瑰色，遠處的松林淡進霧裡](docs/images/woodland-dusk.jpg)

![森語山谷的夜裡：草地上亮著紙燈、香菇燈、星燈與燈柱，上了紅、藍色的椅子在燈下，旁邊浮著一盞從霧外飄來的紙燈](docs/images/woodland-lamps.jpg)

- 日光比較柔，影子不會壓得太重；早晨偏淡紫，黃昏是玫瑰色與薰衣草色。
- 夜晚是深藍色，有月光、有更多星星，路還看得見，不會黑成一片；屋簷底下也留著一點藍。
- 山谷裡的燈是蜂蜜色的，燈暈稍微寬一點：紙燈、香菇燈、星燈、石燈籠、茶爐、紙牆都照它們該有的樣子發光。
- 山谷用霧把還沒走到的地方收起來。這道霧由模組自己畫，子午線把它完整留著，越過霧的盡頭什麼都看不到，不會從霧後面露出地圖的邊。
- 山谷自己的霧之外，空氣只留一層淡淡的薄霾。

子午線認得山谷，是因為模組把山谷和小島的雲放在 150.33 格這個別的世界不會用的高度。不在山谷裡的時候，這些調整全部是零，畫面不會有任何不同。

## 從原始碼打包

需要 Python 3。`shaders/world*/` 底下的入口檔是產生出來的，改了 `scripts/make_entries.py` 的對照表之後要重跑：

```powershell
python scripts/make_entries.py
```

```powershell
python scripts/pack.py
```

`pack.py` 會在 `dist/` 產出可以直接放進 `shaderpacks` 的 zip。開發時也可以把整個資料夾（裡面要有 `shaders/`）直接放進 `shaderpacks`，改完在遊戲裡按 `R` 重新載入。

## 專案結構

```text
shaders/
  lib/           共用的函式：設定、天空與時辰、霧、打光、影子，以及認出《霧宿：森語》的山谷
  program/       每個階段真正的工作
    solid.glsl     地面、方塊、生物、手：只記下表面是什麼
    deferred.glsl  一次替所有實心的東西打光，畫天空，鋪上霧
    water.glsl     水、冰與染色玻璃
    simple.glsl    粒子、線、光柱、雨雪等在畫的當下就打光的東西
    glowpass.glsl、glowspread.glsl  燈暈
    final.glsl     壓進螢幕能顯示的範圍，調色、顆粒、暗角
    shadow.glsl    太陽看見的世界，給影子用
    skyparts.glsl  擋掉遊戲自己的天空，留下模組畫進天空的東西
  world0/ world-1/ world1/   主世界、地獄、終界的入口檔（由腳本產生）
  world_duel/                《霧宿：追放》正面交鋒那片海的入口檔（由腳本產生）
  lang/          設定畫面的文字
  block.properties      哪些方塊算哪一類
  dimension.properties  哪個維度用哪一組入口
  shaders.properties    Iris 的設定與設定畫面
scripts/         檢查、產生入口、打包
assets/logo/     標誌
docs/            英文文件與照片
```

## 參與貢獻

歡迎錯誤修復、畫面調整、相容性修正與文件更新。請先讀[貢獻指南](CONTRIBUTING.md)；程式碼的寫法照 [Mistinn Code Style](CODE_STYLE.md)。

> [!IMPORTANT]
> AI 協助與手寫的貢獻一視同仁，但要標註。**不接受從其他光影包複製來的程式或貼圖**，即使授權看起來允許也一樣。詳見貢獻指南的[使用 AI 工具](CONTRIBUTING.md#使用-ai-工具)與[不抄別人的光影](CONTRIBUTING.md#不抄別人的光影)。

## 授權

Copyright (c) 2026 Keeiv。

子午線以 **AGPL-3.0-only** 授權，完整條文見 [LICENSE](LICENSE)，著作權聲明見 [NOTICE](NOTICE)。

這套光影的每一支著色器都是為它寫的，沒有取自其他光影包。Minecraft 是 Mojang Studios 的商標；本專案與 Mojang、Microsoft 無關。
