# Musicoly

A cross-platform, high-aesthetic local & self-hosted Hi-Fi music player built with **Flutter**, following strict **Protocol-Hub-Driver** modular architecture.

## Key Features

- **Pure Local & Self-Hosted Core**: Zero built-in third-party streaming sources out of the box. Supports concurrent local audio scanning (`flac`, `mp3`, `m4a`, `wav`, `ogg`, `opus`, `alac`, `ape`, `dsf`), local cover fallback (`cover.jpg`, `Folder.jpg`), ID3 tag editing, and WebDAV streaming.
- **High-Aesthetic UI**:
  - `AdaptivePlayerShell` (responsive NavigationRail / BottomBar + MiniPlayer)
  - `GlassNowPlayingPage` (blurred album backdrop + synced lyrics)
  - `DynamicLyricStage` (8 curated visual themes + beat-reactive 3D particles)
  - `ThemeSwitcherUI` (mood & album-art dynamic color palettes)
  - `CarModeView` & `DesktopLyricsOverlay` / `MiniPlayerWindow`
- **Multi-Format Word-by-Word Lyrics**: LRC, VTT, TTML (AMLL), YRC, QRC, and KRC.
- **Pro Audio & Ecosystem**: 10-band EQ presets, ReplayGain, Crossfade, Gapless, Pitch/Speed (0.5x–3.0x), M3U/CSV/JSON backup & restore, LAN Connect, Last.fm / ListenBrainz / Discord RPC.
- **Extensible Plugin System**:
  - **JS Plugins (QuickJS)**: Powered by `pyro_js_plugin_core`, compatible with Spotube JS, LX Music, and MusicFree `.js` plugins.
  - **Unified Media Models**: Powered by [choicenew/pyro-media-models](https://github.com/choicenew/pyro-media-models).
  - **NewPipe Hetu SDK**: [choicenew/newpipe-hetu](https://github.com/choicenew/newpipe-hetu).

## Releases

Pre-built binaries for **Android (APK)**, **Linux**, **Windows**, and **iOS (unsigned)** are automatically built and published via GitHub Actions on every `v*` tag.
