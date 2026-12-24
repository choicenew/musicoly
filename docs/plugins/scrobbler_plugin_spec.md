# Musicoly Scrobbler / 集成插件开发规范 (QuickJS)

Musicoly 遵循**核心极简、能力插件化**原则：
- **OS 原生系统媒体控制**（Windows SMTC、Linux MPRIS、macOS/iOS NowPlaying、Android MediaStyle、Web MediaSession）由宿主内置桥接提供。
- **第三方听歌上报（Scrobbler）、状态同步（Discord RPC）与元信息/封面刮削（Scraper）**均作为独立 QuickJS `.js` 插件运行在沙盒中，不硬编码在核心系统里。

---

## 1. 导出接口总览

每个上报/集成插件脚本需导出以下标准函数（ES Module 或挂在 `globalThis` / `module.exports`）：

| 函数名 | 必选 | 说明 |
| :--- | :---: | :--- |
| `manifest()` | 是 | 返回插件元数据与声明的能力、配置项 |
| `onNowPlaying(track, ctx)` | 否 | 曲目开始播放或切换时触发 |
| `onScrobble(track, ctx)` | 否 | 满足上报阈值（默认播放达 50% 或 4 分钟，取较早者）时触发 |
| `onLove(track, loved, ctx)` | 否 | 用户标记「喜欢 / 取消喜欢」时触发 |
| `onPause(track, ctx)` | 否 | 播放暂停时触发（可选，适用于 Discord RPC 等状态插件） |
| `onStop(ctx)` | 否 | 播放停止或清空队列时触发（可选） |

---

## 2. `manifest()` 返回结构

```js
export function manifest() {
  return {
    id: 'com.example.my_scrobbler',
    name: 'My Scrobbler (JS)',
    version: '1.0.0',
    author: 'Community',
    category: 'scrobbler', // 'scrobbler' | 'scraper' | 'lyrics' | 'source'
    runtime: 'pyro-js',
    description: '简短描述该插件的用途与适用平台。',
    capabilities: ['onNowPlaying', 'onScrobble', 'onLove'],
    scrobbleRule: {
      minPercent: 0.5,
      maxSeconds: 240,
      minTrackSeconds: 30,
    },
    configSchema: [
      {
        key: 'apiToken',
        label: 'API Token',
        type: 'secret',
        required: true,
        placeholder: '输入您的访问令牌',
      },
    ],
  };
}
```

---

## 3. 参数数据结构

### `track` 对象

```json
{
  "id": "track_123",
  "title": "夜曲",
  "artist": "周杰伦",
  "artists": ["周杰伦"],
  "album": "十一月的萧邦",
  "albumArtist": "周杰伦",
  "durationSeconds": 226,
  "trackNumber": 1,
  "mbid": "",
  "artworkUrl": "https://example.com/cover.jpg",
  "startedAt": 1735000000
}
```

### `ctx` 宿主上下文对象

宿主会在沙盒中注入安全的受限能力：

| 属性 / 方法 | 类型 | 说明 |
| :--- | :--- | :--- |
| `ctx.config` | `Record<string, any>` | 用户在插件设置中保存的配置项 |
| `ctx.http.request(opts)` | `async (opts) => Response` | 受沙盒策略约束的 HTTP 请求 |
| `ctx.crypto.md5(input)` | `(str) => string` | MD5 签名辅助（供 Last.fm 等协议使用） |
| `ctx.rpc.update(payload)` | `async (payload) => void` | 桌面端状态桥接（如 Discord RPC） |
| `ctx.rpc.clear()` | `async () => void` | 清除外部状态 |
| `ctx.log.info/warn/error(...)` | `function` | 输出日志到宿主调试控制台 |

---

## 4. 错误处理与重试约定

- 所有钩子函数应返回 `{ ok: boolean, message?: string, retryable?: boolean }`。
- 若网络不可达或上游返回 5xx/429，建议返回 `{ ok: false, retryable: true, message: '...' }`，宿主可据此决定是否加入本地离线重试队列。
- 禁止在插件日志中打印明文 `apiSecret`、`sessionKey` 或 `userToken`。

---

## 5. 官方参考模板

- [`lastfm_scrobbler_plugin.js`](./lastfm_scrobbler_plugin.js)
- [`listenbrainz_scrobbler_plugin.js`](./listenbrainz_scrobbler_plugin.js)
- [`discord_rpc_plugin.js`](./discord_rpc_plugin.js)
