# myMusic / music-lib / SodaM / LX Music 音源适配与自动换源规范

本文档说明 **Musicoly** 如何在 `flutter_js` **QuickJS** 沙盒中运行来自 `mytv-android/myMusic`、`guohuiyuan/music-lib`、`sodahub-org/sodam` 与 **LX Music（洛雪 `.js`）** 生态的音源适配器，并通过 `AutoSourceFallbackService` 实现**跨源并行聚合搜索**与**自动换源容灾**。

> **许可证说明**：`mytv-android/myMusic`、`guohuiyuan/music-lib` 与 `sodahub-org/sodam` 均为 **AGPL-3.0**。Musicoly 仅参考其协议、数据结构与交互设计思路，在本仓库内以独立编写的 clean-room QuickJS 适配器实现。

---

## 1. QuickJS 沙盒约束：Classic Script 规范

Musicoly 的 [`JsPluginEngineService`](../../lib/features/plugin/runtime/js_plugin_engine_service.dart) 基于 `flutter_js`（QuickJS）加载插件，内置以下宿主能力：

- `globalThis.pyroNet.request(req)`：受控 HTTP 请求（返回 `{ status, statusCode, headers, body }`）
- `globalThis.pyroCrypto`：`md5`、`base64Encode` 等摘要/编码工具
- `globalThis.SpotubePlugin`：Spotube JS 生态适配层
- `globalThis.lx`：LX Music（洛雪）事件与 `request` / `utils` 适配层
- `require('axios')` / `require('crypto-js')`：MusicFree CommonJS 垫片

因此所有源码适配器**必须**采用 **Classic Script** 格式（**禁止**使用 ESM `export` / `import`），并同时挂载到 `globalThis` 与 `module.exports`：

```js
(function () {
  function manifest() { /* ... */ }
  async function search(query, page) { /* ... */ }
  async function getStreamUrl(track, quality) { /* ... */ }
  async function getLyrics(track) { /* ... */ }

  globalThis.manifest = manifest;
  globalThis.search = search;
  globalThis.getStreamUrl = getStreamUrl;
  globalThis.getLyrics = getLyrics;

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = { manifest, search, getStreamUrl, getLyrics };
  }
})();
```

---

## 2. 生态适配器映射总览

| 生态 / 参考项目 | Musicoly 适配方式 | 关键字段与约定 |
| :--- | :--- | :--- |
| **`guohuiyuan/music-lib`** | [`music_lib_adapter_plugin.js`](./music_lib_adapter_plugin.js) | 映射 `Song`（`id`/`name`/`artist`/`album`/`duration`/`bitrate`/`source`/`ext`/`cover`/`is_vip`/`is_invalid`）与 `Search`、`GetDownloadURL`、`GetLyrics`、`Parse`；不将 Go 编译进移动端，而是通过用户自建网关或纯 JS 接口适配。 |
| **`sodahub-org/sodam`** | [`sodam_source_adapter_plugin.js`](./sodam_source_adapter_plugin.js) | 保留目标音质与实际音质对比（`requestedQuality` / `actualQuality` / `downgraded`），支持 UI 诚实展示降档提示；遵循 `vocal === 2` 表示纯音乐（instrumental）的歌词约定。 |
| **`mytv-android/myMusic`** | `AutoSourceFallbackService` + LX Music 垫片 | 借鉴聚合搜索去重、来源优先级/自动换源与 LX 音质阶梯回退（`320k → 128k → flac → flac24bit`）。 |
| **LX Music（洛雪 `.js`）** | `JsPluginEngineService` 内置 `globalThis.lx` | 自动识别包含 `globalThis.lx` / `lx.on(` 的脚本为 `JsPluginEcosystem.lxMusic`，通过 `lx.request` 桥接至 `pyroNet.request`。 |

---

## 3. 跨源聚合搜索与自动换源 (`AutoSourceFallbackService`)

核心实现位于 [`lib/features/plugin/runtime/auto_source_fallback_service.dart`](../../lib/features/plugin/runtime/auto_source_fallback_service.dart)。

### 3.1 并行聚合搜索：`aggregatedSearch(query, {page = 1})`

1. 读取所有 `enabled == true` 的已加载 JS 插件。
2. 使用 `Future.wait` **并行**调用各插件的 `search(query, page)`；单个插件报错仅记录 `debugPrint` 并降级为空结果，不阻断其他源。
3. 使用规范化指纹 `normalizeFingerprint(artist, title)`（格式：`normalized_artist::normalized_title`，保留中文/字母/数字并折叠标点与空白）进行**去重合并**。
4. 返回 `List<AggregatedTrackResult>`：
   - 保留 `sources: List<TrackSourceRef>`（记录每个命中插件的 `pluginId`、`pluginName`、`ecosystem`、`sourceId` 与原始 `rawTrack`）。
   - 自动补全缺失的 `album`、`durationSeconds`、`artworkUrl`。

### 3.2 自动换源解析：`resolveStreamWithFallback(track, {preferredPluginId})`

解析候选顺序如下：
1. 调用方显式指定的 `preferredPluginId`（若已加载且启用）。
2. `AggregatedTrackResult.sources` 中曾命中该曲目的插件（优先使用对应插件的原始 `rawTrack`）。
3. 其余所有已启用的 JS 插件（作为最终容灾备份）。

若某插件抛出异常、返回 `null` 或返回空 URL，服务会使用 `debugPrint` 记录每一步回退信息，并自动切换至下一个候选插件，直到成功解析出可播放 URL 并返回 `ResolvedStreamResult`（含 `attemptedPluginIds`）。

---

## 4. 验证方式

运行以下测试在真实 QuickJS 环境中验证适配器加载、聚合去重与自动换源：

```bash
LD_LIBRARY_PATH=/home/antigravity/choicenew/musicoly/build/linux/x64/release/bundle/lib \
  flutter test test/auto_source_fallback_test.dart
```

---

## 5. 相关文件

- [`music_lib_adapter_plugin.js`](./music_lib_adapter_plugin.js)
- [`sodam_source_adapter_plugin.js`](./sodam_source_adapter_plugin.js)
- [`scrobbler_plugin_spec.md`](./scrobbler_plugin_spec.md)
- [`lib/features/plugin/runtime/auto_source_fallback_service.dart`](../../lib/features/plugin/runtime/auto_source_fallback_service.dart)
- [`test/auto_source_fallback_test.dart`](../../test/auto_source_fallback_test.dart)
