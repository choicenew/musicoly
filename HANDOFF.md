# Musicoly Overhaul Handoff & Progress

> Last updated: 2026-12-26 (UTC)  
> Repo: `choicenew/musicoly` (App name: **Musicoly**, Dart package name: `pyro_music`)

This file captures the exact current state, completed work, known blockers, and step-by-step instructions so any AI agent can resume without re-investigating from scratch.

---

## 1. Completed in This Session

### A. Theme Unification (`lib/`)
- Added `lib/core/design/musicoly_theme.dart`:
  - `MusicolyTheme.light()` / `MusicolyTheme.dark(amoledDark: ...)`
  - Warm washi light (`#F6F2E9`, rail `#FAF7F0`, card `#FDFBF6`) & obsidian dark (`#151412`, rail `#11100E`, card `#1E1C19`)
  - Vermilion primary (`#C84B31` / `#E06B52`), celadon secondary (`#4F7A70` / `#72A499`), brass tertiary (`#B58A44` / `#D4AE6A`)
  - `TactileSurfaceDecorator` mirroring `choicenew/material_ui`'s `MaterialSurfaceDecorator` API contract.
- Updated:
  - `lib/main.dart` (wired `MusicolyTheme`, title `'Musicoly'`, warm obsidian error bg)
  - `lib/features/settings/providers/user_preferences_provider.dart` (+ `.freezed.dart`): default accent `0xFFC84B31`
  - `lib/features/home/presentation/home_page.dart`
  - `lib/features/home/presentation/widgets/home_header.dart`
  - `lib/features/home/presentation/widgets/home_section_renderer.dart`
  - `lib/presentation/widgets/layout/main_layout.dart`
- **Note on `choicenew/material_ui`**: Flutter `3.50.0` deprecates `package:flutter/material.dart` in favor of standalone `package:material_ui/material_ui.dart` (`ThemeData`/`ThemeExtension` types are incompatible across the two). CI only checks out `choicenew/musicoly`, so a bare `path: ../material_ui` was NOT added yet. Keep `TactileSurfaceDecorator` until a repo-wide import migration is scheduled.
- Verified: `flutter analyze` on all 7 authored/edited Dart files -> **0 errors, 0 warnings**; zero `print(` in `lib/`.

### B. Clean Linux Release Screenshots (`docs/screenshots/`)
- Fixed the old **80px bottom black bar** caused by `linux/runner/my_application.cc:56` (`1280×720`) vs Xvfb (`1280×800`).
- Rebuilt `flutter build linux --release` and re-captured all 10 PNGs at exact `1280×720` (`bottom_black_bar=0px`):
  `home.png`, `library.png`, `search.png`, `plugins_store.png`, `plugins_installed.png`, `settings.png`, `settings_scrolled.png`, `share_receipt.png`, `share_vinyl.png`, `share_persona.png`.
- **Do NOT replace `musicoly_demo.gif` with fake/simulated playback.**

### C. Website Redesign & GitHub Pages Fix (`site/`, `.github/workflows/pages.yml`)
- Fixed `.github/workflows/pages.yml` to copy `*.png`, `*.gif`, `*.mp4`, `*.webm` from `docs/screenshots/` to `site/screenshots/`, plus `assets/pyro_music-logo.png` (and hero banner) to `site/assets/`.
- Rewrote `site/index.html` and created `site/style.css` from scratch:
  - Original washi / obsidian / vermilion / celadon design (does NOT copy Coda HTML/CSS/colors).
  - Real logo (`assets/pyro_music-logo.png`), automatic ZH/EN detection + toggle, light/dark toggle.
  - Original slogan: **「集百家之长，自由拼装你的音乐宇宙。」 / "Best of All Worlds. Assemble Your Music Universe."**
  - Clear distinction between App name `Musicoly` vs package name `pyro_music`, and between `musicoly/packages/` vs top-level `choicenew/packages`.
  - Ready `<video>` slot in the hero stage for when a real playback `.mp4`/`.webm` is recorded.
- Verified: staged `site/` has **12/12** live asset paths resolved, **89/89** i18n keys aligned in `zh`/`en`, JS `node --check` passed.

### D. README & Package README Audit (`README.md`)
- Updated `README.md` with original slogan, ZH/EN intro, `Musicoly` vs `pyro_music`, `musicoly/packages/` vs `choicenew/packages`, downloads + sponsor section up front.
- Verified: **38/38** relative links/images valid.
- Read-only audit:
  - `/home/antigravity/choicenew/musicoly/packages`: 60 `pubspec.yaml` packages (6 OK, **54 nested sub-packages missing `README.md`**; all 11 domain top-level folders have `README.md`).
  - `/home/antigravity/choicenew/packages`: 303 `pubspec.yaml` packages (300 OK, **3 missing** — all under legacy `迭代package/`).

---

## 2. Exact Blockers to Real Linux Playback Demo

1. **No Linux `just_audio` backend wired**: `pubspec.yaml` has `just_audio` + `media_kit` + `media_kit_libs_linux`, but `just_audio_media_kit` is missing and `MediaKit.ensureInitialized()` is never called in `lib/`.
2. **`ServiceRegistry` GetIt type assertion failure on Linux startup** (`package:get_it/get_it_impl.dart:578`): all 10 core services fail auto-registration, leaving `PlaybackServiceImpl - native` unavailable.
3. **Missing local demo asset**: `lib/features/plugin/runtime/default_system_plugin.dart:42` references `asset://assets/audio/demo.mp3`, which does not exist in the repo.
4. **No runnable open-stream `.js` plugin in `docs/plugins/plugins_index.json`**: all 8 indexed JS plugins are scrobblers/RPC, metadata/lyrics-only, or templates pointing to `example.invalid` / external `pyroSigner`. Only legacy Hetu `docs/plugins/radio_browser_plugin.ht` hits a live open API (`de1.api.radio-browser.info`, HTTP 200).

---

## 3. Next Steps (In Order)

1. **Fix Linux audio backend & startup service registration**:
   - Add/wire `just_audio_media_kit` and call `MediaKit.ensureInitialized()` (or route `PlaybackServiceImpl` to `media_kit` on Linux).
   - Fix `ServiceRegistry` GetIt generic registration so `PlaybackServiceImpl - native` and core services register cleanly on Linux startup.
   - Remove or replace the dead `asset://assets/audio/demo.mp3` reference in `default_system_plugin.dart`.
2. **Add a real, runnable open-stream QuickJS `.js` plugin**:
   - Port `docs/plugins/radio_browser_plugin.ht` to a runnable QuickJS plugin (e.g. `docs/plugins/radio_browser_plugin.js`) and index it in `docs/plugins/plugins_index.json`.
   - Use `de1.api.radio-browser.info` (HTTP 200) or verified open streams (e.g. `https://ice6.somafm.com/groovesalad-128-mp3`, probed with `ffprobe`).
3. **Rebuild Linux release & record REAL playback animation**:
   - Launch on Xvfb `1280×720`, load the real JS plugin, play a real track/stream, record clean `1280×720` video (`docs/screenshots/musicoly_demo.mp4` and/or `.webm` + optimized `docs/screenshots/musicoly_demo.gif`).
4. **Wire the real playback video into `site/index.html` and `README.md`**, then commit & push to `main`.
5. *(Optional)* Fill in the 54 missing nested `README.md` files under `musicoly/packages/`.
