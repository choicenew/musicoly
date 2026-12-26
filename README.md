<div align="center">

<img src="assets/pyro_music-logo.png" alt="Musicoly Logo" width="112" height="112" />

# Musicoly

**集百家之长，自由拼装你的音乐宇宙。**  
**Best of All Worlds. Assemble Your Music Universe.**

> **中文**：开源、跨平台、插件驱动的模块化音乐播放器。本地无损曲库 + 多生态 QuickJS 插件沙盒 + 和纸与黑胶美学，覆盖 Android / Android TV / Windows / Linux / iOS。  
> **English**: An open-source, cross-platform, plugin-driven modular music player combining lossless local playback, multi-ecosystem QuickJS plugin sandboxing, and washi/vinyl visual craft across Android, Android TV, Windows, Linux, and iOS.

> **命名说明 / Naming Note**：应用对外品牌名为 **Musicoly**；由于历史代码演进，Flutter 工程内部的 Dart 包名（见 [`pubspec.yaml`](pubspec.yaml)）仍为 `pyro_music`。  
> The user-facing app name is **Musicoly**, while the internal Dart package name in [`pubspec.yaml`](pubspec.yaml) remains `pyro_music`.

🌐 **[双语官网 / Bilingual Site: choicenew.github.io/musicoly](https://choicenew.github.io/musicoly/)** · 📦 **[下载最新版 / Latest Release](https://github.com/choicenew/musicoly/releases/latest)**

<p>
  <a href="https://github.com/choicenew/musicoly/releases/latest">
    <img src="https://img.shields.io/github/v/release/choicenew/musicoly?style=flat-square&color=C84B31&label=Latest%20Release" alt="Latest Release" />
  </a>
  <a href="https://github.com/choicenew/musicoly/releases/latest">
    <img src="https://img.shields.io/badge/Platform-Android%20%7C%20TV%20%7C%20Windows%20%7C%20Linux%20%7C%20iOS-2D4263?style=flat-square" alt="Platforms" />
  </a>
  <a href="https://flutter.dev">
    <img src="https://img.shields.io/badge/Flutter-3.50-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter 3.50" />
  </a>
  <a href="packages/music_source/pyro_js_plugin_core">
    <img src="https://img.shields.io/badge/Runtime-QuickJS%20(flutter__js)-F7DF1E?style=flat-square&logo=javascript&logoColor=black" alt="QuickJS flutter_js" />
  </a>
  <a href="LICENSE">
    <img src="https://img.shields.io/badge/License-MIT-22C55E?style=flat-square" alt="MIT License" />
  </a>
</p>

<p>
  <a href="#-为什么选择-musicoly">核心价值</a> ·
  <a href="#-下载与安装">立即下载</a> ·
  <a href="#-赞助支持--sponsor">赞助支持</a> ·
  <a href="#-界面预览">界面预览</a> ·
  <a href="#-插件生态与开发文档">插件生态</a> ·
  <a href="#-架构与双层-packages-目录说明">架构与 Packages</a> ·
  <a href="#-快速开始">快速开始</a>
</p>

<img src="assets/pyro_music-hero-banner.png" alt="Musicoly Hero Banner" width="100%" />

</div>

---

> **纯本地 & 零内置音源核心 / Clean Core Guarantee**：Musicoly 出厂不内置任何第三方受版权保护的流媒体音源。所有在线解析、歌词增强、听歌上报与元信息刮削均通过独立、可审查的 **QuickJS `.js` 插件沙盒**按需加载，让宿主核心保持纯净、透明与可扩展。

---

## ✨ 为什么选择 Musicoly？

| 维度 | 核心亮点 |
| :--- | :--- |
| **🎧 本地无损 & 远程曲库** | 并发扫描本地无损音频（`flac`、`mp3`、`m4a`、`wav`、`ogg`、`opus`、`alac`、`ape`、`dsf`），支持 **WebDAV / Navidrome / Subsonic** 远程挂载、**GitHub Gist & Gitee** 云端歌单同步、内置标签编辑器与目录封面回退（`cover.jpg` / `Folder.jpg`），以及智能播放列表规则引擎与 M3U / CSV / JSON 导入导出。 |
| **🧩 多生态 QuickJS 插件沙盒** | 基于 [`flutter_js`](https://pub.dev/packages/flutter_js) **QuickJS 沙盒**（[`pyro_js_plugin_core`](packages/music_source/pyro_js_plugin_core)），原生兼容 **Spotube JS / LX Music（洛雪 `.js`）/ MusicFree（`.js`）/ Pyro JS** 插件规范，同时保留旧版 **`.ht`（Hetu Script）** 插件兼容支持；所有插件均可独立审查、热插拔与卸载。 |
| **🔎 聚合搜索与自动换源** | 支持多音源并行搜索、基于规范指纹的自动去重与结果聚合；当主音源播放失败或失效时，智能中枢自动切换备用音源无缝续播。 |
| **📺 全平台 + Android TV 遥控** | 一套代码覆盖 **Android / Android TV / Windows / Linux / iOS**；针对大屏电视设备提供完整的 **方向键焦点导航**（D-Pad Focus），同时具备自适应 `NavigationRail` / 底部栏与车载模式（`CarModeView`），并直通 OS 原生媒体控制（SMTC / MPRIS / MediaStyle / NowPlaying）。 |
| **🎵 专业播放与多格式歌词** | 音频引擎支持 **10 段 EQ**、**ReplayGain**、**变速变调（0.5x–3.0x）**、**Gapless** 无缝播放、**Crossfade** 淡入淡出；歌词引擎支持 **LRC / VTT / TTML (AMLL) / QRC / YRC / KRC** 多格式与逐字歌词渲染、悬浮歌词窗及 **8 套动态歌词舞台**（极光 / 黑胶 / 霓虹 / 极简 / 落日 / 赛博 / 森屿 / 丝绒）。 |
| **🔌 插件化 Scrobbler 与刮削** | **Last.fm**、**ListenBrainz**、**Discord RPC**、**MusicBrainz / CoverArt** 刮削及 **LRCLIB** 歌词均由外部 JS 插件驱动，宿主核心零硬编码耦合。 |
| **🧾 分享画报与听歌统计** | 内置 **24 小时听歌统计回顾看板**，支持一键导出热敏听歌小票、黑胶唱片画报与听歌人格测试卡（3x 高清 PNG）。 |

---

## 📦 下载与安装

前往 [**GitHub Releases（最新版本）**](https://github.com/choicenew/musicoly/releases/latest) 获取由 GitHub Actions 自动构建的预编译安装包：

| 平台 | 构建产物 | 说明 |
| :--- | :--- | :--- |
| **Android / Android TV** | `app-release.apk` | 通用 Release APK，兼容手机、平板与电视盒子 |
| **Windows (x64)** | `musicoly-windows-x64.zip` | 解压即用，已内置 VC++ 运行时 DLL |
| **Linux (x64)** | `musicoly-linux-x64.tar.gz` | Release 打包目录（依赖 `libmpv` 与 GTK3） |
| **iOS (Unsigned)** | `musicoly-ios-unsigned.ipa` | 未签名 IPA，需使用自签工具（如 AltStore / Sideloadly）安装 |

> **Android 覆盖安装提示**：如果从旧版本或不同签名来源（例如本地调试包与 CI Release 包）升级安装时提示「签名不一致 / 无法安装」，请先卸载旧版本（建议提前在应用内导出歌单备份），再安装最新 APK。

---

## ☕ 赞助支持 / Sponsor

Musicoly 始终坚持**免费、开源、纯净无内置音源**。你的赞助将直接用于：

1. **Apple App Store 开发者年费与签名上架**（让 iOS 用户无需通过 AltStore / Sideloadly 侧载未签名 IPA）；
2. **Google Play 开发者账号与合规上架**（让 Android / Android TV 用户获得自动更新与商店分发）；
3. **持续维护多平台 CI 构建与纯净版发行**（Android / TV / Windows / Linux / iOS）。

> **Sponsoring clean-core store distribution**: Sponsorship directly funds Apple Developer Program and Google Play publishing fees so we can ship the clean, zero-built-in-source edition of Musicoly directly on the App Store and Google Play.  
> 如需了解赞助方式或参与支持，欢迎前往仓库 [**GitHub Issues**](https://github.com/choicenew/musicoly/issues) 联系维护者（或在项目后续开通 GitHub Sponsors 后支持）。

---

## 🖼️ 界面预览

以下为 Linux Release 实机截图（位于 [`docs/screenshots/`](docs/screenshots/)）：

| 首页（和纸触感 · 翻滚数字 · 小票/画报入口） | 曲库（拖拽导入 · JS 插件刮削 · 快捷筛选） |
| :---: | :---: |
| ![首页](docs/screenshots/home.png) | ![曲库](docs/screenshots/library.png) |

| JS 插件中心与第三方商店（QuickJS · 订阅源） | JS 插件已安装（GitHub 拉取 → QuickJS 运行） |
| :---: | :---: |
| ![JS 插件商店](docs/screenshots/plugins_store.png) | ![已安装 JS 插件](docs/screenshots/plugins_installed.png) |

| 音乐画报工坊 · 热敏听歌小票（3x 高清 PNG） | 黑胶唱片画报（唱片纹理 · 策展排版） |
| :---: | :---: |
| ![听歌小票](docs/screenshots/share_receipt.png) | ![黑胶画报](docs/screenshots/share_vinyl.png) |

| 听歌人格测试卡（稀有度徽章 · 情绪维度） | 设置（主题预设 · Gapless · ReplayGain） |
| :---: | :---: |
| ![听歌人格](docs/screenshots/share_persona.png) | ![设置](docs/screenshots/settings_scrolled.png) |

---

## 🧩 插件生态与开发文档

所有插件均在受控沙盒中运行，按需声明能力（`source` / `lyrics` / `scrobbler` / `scraper`），可热插拔加载与卸载。

### 开发规范文档
- [Scrobbler / 集成插件开发规范（QuickJS）](docs/plugins/scrobbler_plugin_spec.md) — `manifest()`、`onNowPlaying`、`onScrobble`、`onLove`、`onPause`、`onStop` 标准接口定义
- [多音源聚合与自动换源规范（QuickJS）](docs/plugins/mymusic_source_spec.md) — `myMusic` / `music-lib` / `sodam` / LX Music 经典脚本适配规范与 `AutoSourceFallbackService` 说明
- [外部请求签名桥接规范（`pyroSigner`）](docs/plugins/signer_bridge_spec.md) — 通用 `POST /sign` 插件桥接契约（主 App 零专有二进制/零硬编码耦合，纯插件侧按需加载）
- [超级通用插件端口与多态实体规范（V2.0）](docs/UNIVERSAL_PLUGIN_PORT_SPEC.md) — `PluginCapability`、多态 DTO 与智能中枢调度规范
- [插件开发规范（Hetu / 通用）](docs/plugins/PLUGIN_DEVELOPMENT_SPEC.md)
- [插件目录索引（Hetu SDK & 示例）](docs/plugins/README.md)

### 内置可运行参考插件

| 插件脚本 | 类型 | 用途说明 |
| :--- | :---: | :--- |
| [`lastfm_scrobbler_plugin.js`](docs/plugins/lastfm_scrobbler_plugin.js) | QuickJS | Last.fm 听歌记录上报、Now Playing 与红心同步 |
| [`listenbrainz_scrobbler_plugin.js`](docs/plugins/listenbrainz_scrobbler_plugin.js) | QuickJS | ListenBrainz 开源听歌历史记录与反馈上报 |
| [`discord_rpc_plugin.js`](docs/plugins/discord_rpc_plugin.js) | QuickJS | Discord Rich Presence 正在播放状态同步 |
| [`musicbrainz_scraper_plugin.js`](docs/plugins/musicbrainz_scraper_plugin.js) | QuickJS | MusicBrainz 与 Cover Art Archive 元信息/高清封面刮削 |
| [`lrclib_lyrics_plugin.js`](docs/plugins/lrclib_lyrics_plugin.js) | QuickJS | LRCLIB 同步歌词与纯文本歌词检索 |
| [`music_lib_adapter_plugin.js`](docs/plugins/music_lib_adapter_plugin.js) | QuickJS | `music-lib` 多源结构适配器（搜索 / 音质降级回退 / 歌词） |
| [`sodam_source_adapter_plugin.js`](docs/plugins/sodam_source_adapter_plugin.js) | QuickJS | `sodam` 音源适配器（实际音质标示 / 纯音乐歌词跳过） |
| [`external_signer_source_plugin.js`](docs/plugins/external_signer_source_plugin.js) | QuickJS | 通用外部签名桥接（`pyroSigner`）音源插件模板 |
| [`STANDARD_PLUGIN_TEMPLATE.ht`](docs/plugins/STANDARD_PLUGIN_TEMPLATE.ht) | Hetu | 旧版 `.ht` 标准插件模板 |
| [`lrclib_lyrics_plugin.ht`](docs/plugins/lrclib_lyrics_plugin.ht) | Hetu | LRCLIB 歌词插件（Hetu 版） |
| [`qq_lyrics_plugin.ht`](docs/plugins/qq_lyrics_plugin.ht) | Hetu | QQ 歌词插件示例（Hetu 版） |
| [`open_rule_source_plugin.ht`](docs/plugins/open_rule_source_plugin.ht) | Hetu | 开放规则音源示例（Hetu 版） |
| [`radio_browser_plugin.ht`](docs/plugins/radio_browser_plugin.ht) | Hetu | Radio Browser 网络电台插件（Hetu 版） |
| [`podcast_itunes_rss_plugin.ht`](docs/plugins/podcast_itunes_rss_plugin.ht) | Hetu | iTunes & RSS 播客插件（Hetu 版） |

### 关联开源基础包
- [`choicenew/pyro-media-models`](https://github.com/choicenew/pyro-media-models) — 统一媒体数据模型
- [`choicenew/newpipe-hetu`](https://github.com/choicenew/newpipe-hetu) — 纯 Hetu Script NewPipe / YouTube 提取器 SDK

---

## 🏗️ 架构与双层 `packages/` 目录说明

### 分层架构

Musicoly 采用严格的 **Protocol – Hub – Driver – Connector – UI** 模块化分层架构：

```mermaid
flowchart TB
    UI["UI Layer\n(AdaptiveShell / GlassNowPlaying / DynamicLyricStage / DesktopKit)"]
    Conn["Connector Layer\n(Riverpod State & Orchestration)"]
    Hub["Hub Layer\n(Smart Router / Fallback / Fingerprint Dedup)"]
    Proto["Protocol Layer\n(Capability Contracts & Polymorphic DTOs)"]

    subgraph Drivers["Driver Layer (Pluggable Backends)"]
        Local["Local Scanner & Tag Editor\n(FLAC/MP3/ALAC/DSF/WebDAV/Subsonic)"]
        Audio["Audio Engine\n(just_audio / media_kit / 10-Band EQ / ReplayGain)"]
        QuickJS["QuickJS Sandbox (flutter_js)\n(Spotube JS / LX / MusicFree / Pyro JS / Scrobblers)"]
        Hetu["Legacy Hetu Runtime (.ht)\n(Backward Compatibility)"]
        Lyric["Multi-Format Lyric Engine\n(LRC / VTT / TTML / QRC / YRC / KRC)"]
    end

    UI --> Conn --> Hub --> Proto
    Hub --> Local
    Hub --> Audio
    Hub --> QuickJS
    Hub --> Hetu
    Hub --> Lyric
```

### 两层 `packages/` 的区别

在 **choicenew** 生态中存在两个职责不同的 `packages/` 目录，请勿混淆：

| 目录 | 定位与职责 | 代表内容 |
| :--- | :--- | :--- |
| **[`musicoly/packages/`](packages/README.md)**<br>（本仓库内部） | **Musicoly 音乐领域微包**：围绕播放器业务域拆分，每个域按 `protocol / hub / driver / connector / ui` 五层组织。 | `audio_player`、`desktop_kit`、`lyric`、`music_source`（含 `pyro_js_plugin_core` / `pyro_lx_music_driver` / `pyro_music_free_driver` / `pyro_spotube_driver` / `pyro_source_match`）、`player_effects`、`scrobbler`、`sponsor_block`、`storage_backup`、`tag_editor`、`theme_aesthetic`、`visual_stage` |
| **[`choicenew/packages`](https://github.com/choicenew/packages)**<br>（顶层共享生态仓库） | **跨应用共享微包生态**：面向多款应用复用的底层基础设施、媒体模型、通用源协议、插件运行时、同步、AI 与渲染能力。 | `core`、`media`、`source`、`sync`、`clouddrive`、`render`、`viewers`、`wallpaper`、`sample_plugins_js` 等 |

---

## 🚀 快速开始

### 环境要求
- Flutter **3.50** / Dart SDK `>=3.8.0`
- Linux 构建额外依赖：`clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libmpv-dev libsecret-1-dev libjsoncpp-dev libayatana-appindicator3-dev libnotify-dev`
- Windows / Android / iOS 按官方 Flutter 工具链配置

### 本地运行与构建

```bash
# 1. 克隆仓库
git clone https://github.com/choicenew/musicoly.git
cd musicoly

# 2. 获取依赖
flutter pub get

# 3. 运行（按平台选择目标设备）
flutter run -d linux     # 或 windows / android / ios

# 4. 构建 Release 产物
flutter build apk --release
flutter build windows --release
flutter build linux --release
flutter build ios --release --no-codesign
```

---

## 🙏 生态致谢与设计参考

Musicoly 在交互美学、播放体验、架构设计与插件兼容性上深受以下优秀开源项目启发，在此致以诚挚感谢：

- **播放器设计与体验**：[YesPlayMusic](https://github.com/qier222/YesPlayMusic) · [Feishin](https://github.com/jeffvli/feishin) · [Spotube](https://github.com/KRTirtho/spotube) · [Harmonoid](https://github.com/harmonoid/harmonoid) · [Metrolist](https://github.com/mostafaalagamy/Metrolist) · [AlgerMusicPlayer](https://github.com/algerkong/AlgerMusicPlayer)
- **歌词舞台与生态组件**：Folia major · [myMusic](https://github.com/mytv-android/myMusic) · [music-lib](https://github.com/guohuiyuan/music-lib) · [sodam](https://github.com/sodahub-org/sodam)

---

## 📄 开源协议

本项目基于 [MIT License](LICENSE) 开源。欢迎通过 Issue 与 Pull Request 参与贡献，或分享你编写的 QuickJS 插件！
