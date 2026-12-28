# Musicoly DESIGN.md

> Single source of truth for **Musicoly** (`pyro_music`) visual identity across Flutter (`lib/`, `packages/`) and the web showcase (`site/`).  
> Every UI agent must follow these tokens and rules before creating or editing widgets.

---

## 1. Design Thesis

**Warm Tactile Archival Audio.**  
Musicoly blends restrained **Japanese washi paper** light surfaces and **warm obsidian** dark surfaces with crisp **single-direction top-lit micro-skeuomorphism** (`TactilePressSurface`, `AcrylicCdCase`, `WaveformProgressBar`, `TactileRotaryKnob`) and **editorial social cards**.

- **Do**: flat, sharp typography and tabular numbers; depth lives only on card rims, hinges, and shadows.
- **Don't**: generic white-and-purple gradients, unstyled Material defaults, heavy drop shadows on dark mode, or fake hardcoded listening stats.

---

## 2. Color Tokens (`TactilePalette`)

| Role | Light (Washi) | Dark (Obsidian) | Usage |
| :--- | :--- | :--- | :--- |
| Canvas / Paper | `#F6F2E9` | `#151412` | Scaffold background |
| Rail / Nav Surface | `#FAF7F0` | `#11100E` | Left navigation rail, docked bars |
| Card / Elevated | `#FDFBF6` | `#1E1C19` | Cards, sheets, tactile controls |
| Primary Ink | `#1F1D1A` | `#F3EFE6` | Headlines, titles, active icons |
| Muted Ink | `#6B655B` | `#A29B8E` | Subtitles, timestamps, hints |
| Primary Accent (Vermilion) | `#C84B31` | `#E06B52` | Primary CTAs, active waveform, stamps |
| Secondary Accent (Celadon) | `#4F7A70` | `#72A499` | Local library, persona, calm states |
| Tertiary Accent (Brass) | `#B58A44` | `#D4AE6A` | Vinyl / hardware highlights |

### Dark-Mode Tactile Rules
- Replace heavy black drop shadows with **1px top-edge highlight** (`Colors.white @ 10–14%`) and a one-step lighter card base (`#1E1C19` on `#151412`).
- Lower procedural grain opacity to **`~2.2%`** (light mode uses **`~4.5%`**).

---

## 3. Typography & Hierarchy

- **Screen titles**: bold (`w800`), tight tracking (`-0.4`), left-aligned.
- **Track titles**: `w700–w800`, single line with ellipsis.
- **Metadata / Timestamps / Catalog codes**: monospace with **`FontFeature.tabularFigures()`** (e.g. `03:42`, `NOW PLAYING`, `CAT. MCL-027`).
- **Internationalization**: ALL visible UI strings must come from **`AppLocalizations.of(context)`** (`lib/l10n/app_en.arb` + `lib/l10n/app_zh.arb`).

---

## 4. Core Component Recipes

1. **`WashiPaperBackground`** (`lib/core/design/tactile_widgets.dart`) — subtle deterministic fiber/grain paper base.
2. **`TactilePressSurface`** (`lib/core/design/tactile_widgets.dart`) — damped spring press (`scale: 0.975`), 1px top rim light, `TactileHaptics.detent()/press()`.
3. **`AcrylicCdCase`** (`lib/core/design/tactile_music_widgets.dart`) — 3D translucent hinged CD jewel case with slowly spinning holographic disc.
4. **`WaveformProgressBar`** (`lib/core/design/tactile_music_widgets.dart`) — interactive vertical-bar waveform scrubber (vermilion played, muted unplayed, haptic ticks on seek).
5. **`FloatingGlassMiniPlayer`** (`lib/core/design/tactile_music_widgets.dart`) — frosted capsule dock (`sigma: 20`) with mini holographic disc thumbnail.
6. **`TactileRotaryKnob`** (`lib/core/design/tactile_music_widgets.dart`) — 24-tick recessed dial for EQ / gain / speed.
7. **`RollingDigitsText`** (`lib/core/design/tactile_widgets.dart`) — odometer-style animated tabular counter (use only with real data; show honest empty badges when unpopulated).

---

## 5. Layout & Responsive Rules

- **Small screens (`< 620px`)**: `HomeHeader` stacks greeting row above `Wrap` of CTA buttons — never squeeze Chinese/English text into a vertical column.
- **Desktop PlayerPage**: constrain waveform scrubber and transport controls to **`maxWidth: 520`** centered below `AcrylicCdCase`.
- **Plugin Badges**: keep `PluginRuntimeType.badge` to **2 uppercase characters** (`JS`, `LX`, `MF`, `SP`, `HT`) so badges never wrap awkwardly.
- **Empty States**: never fabricate listening stats (`1,248`, `86.5h`). Use honest skeleton/status pills (`Pending` / `No Data` / `Not Linked`).

---

## 6. Shipping Checklist

1. Colors come from `TactilePalette` / `MusicolyTheme` (both light & dark verified).
2. Strings live in `app_en.arb` and `app_zh.arb` (`flutter gen-l10n` run).
3. Zero `print(` in `lib/` (use `debugPrint`).
4. `flutter analyze` passes with 0 errors.
5. Real `1280×720` Linux screenshot inspected before claiming UI completion.
