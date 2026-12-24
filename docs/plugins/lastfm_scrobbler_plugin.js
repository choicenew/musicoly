/**
 * Last.fm Scrobbler (JS) — Musicoly QuickJS Plugin Template
 *
 * Implements standard `manifest()` + `onNowPlaying` / `onScrobble` / `onLove` hooks.
 * Runs inside the QuickJS plugin sandbox; NOT built into Musicoly core.
 */

const LASTFM_API_ENDPOINT = 'https://ws.audioscrobbler.com/2.0/';

export function manifest() {
  return {
    id: 'store_lastfm_scrobbler',
    name: 'Last.fm Scrobbler (JS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: 'scrobbler',
    runtime: 'pyro-js',
    description: '插件化 Last.fm 听歌上报脚本，支持正在播放、Scrobble 上报与喜欢状态同步。',
    capabilities: ['onNowPlaying', 'onScrobble', 'onLove'],
    scrobbleRule: {
      minPercent: 0.5,
      maxSeconds: 240,
      minTrackSeconds: 30,
    },
    configSchema: [
      {
        key: 'apiKey',
        label: 'Last.fm API Key',
        type: 'string',
        required: true,
        placeholder: '从 last.fm/api/account/create 获取',
      },
      {
        key: 'apiSecret',
        label: 'Last.fm Shared Secret',
        type: 'secret',
        required: true,
      },
      {
        key: 'sessionKey',
        label: 'Session Key (sk)',
        type: 'secret',
        required: true,
      },
    ],
  };
}

function buildApiSignature(params, apiSecret, md5) {
  const keys = Object.keys(params)
    .filter((k) => k !== 'format' && k !== 'callback' && params[k] !== undefined && params[k] !== null)
    .sort();
  const base = keys.map((k) => `${k}${params[k]}`).join('') + apiSecret;
  return md5(base);
}

function encodeForm(params) {
  return Object.entries(params)
    .filter(([, v]) => v !== undefined && v !== null && v !== '')
    .map(([k, v]) => `${encodeURIComponent(k)}=${encodeURIComponent(String(v))}`)
    .join('&');
}

async function callLastfm(method, extraParams, ctx) {
  const { apiKey, apiSecret, sessionKey } = ctx?.config || {};
  if (!apiKey || !apiSecret || !sessionKey) {
    return { ok: false, retryable: false, message: '缺少 Last.fm API Key / Secret / Session Key 配置' };
  }

  const params = {
    method,
    api_key: apiKey,
    sk: sessionKey,
    ...extraParams,
  };
  params.api_sig = buildApiSignature(params, apiSecret, ctx.crypto.md5);
  params.format = 'json';

  try {
    const res = await ctx.http.request({
      url: LASTFM_API_ENDPOINT,
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: encodeForm(params),
    });

    if (res.status >= 200 && res.status < 300) {
      return { ok: true, data: res.json ? res.json() : res.body };
    }
    return {
      ok: false,
      retryable: res.status >= 500 || res.status === 429,
      message: `Last.fm API error: HTTP ${res.status}`,
    };
  } catch (err) {
    ctx?.log?.warn?.(`[Last.fm] ${method} failed: ${err?.message || err}`);
    return { ok: false, retryable: true, message: String(err?.message || err) };
  }
}

export async function onNowPlaying(track, ctx) {
  if (!track?.title || !track?.artist) {
    return { ok: false, retryable: false, message: '缺少曲目标题或艺术家信息' };
  }
  return callLastfm(
    'track.updateNowPlaying',
    {
      artist: track.artist,
      track: track.title,
      album: track.album || '',
      duration: track.durationSeconds ? Math.round(track.durationSeconds) : undefined,
      mbid: track.mbid || '',
    },
    ctx,
  );
}

export async function onScrobble(track, ctx) {
  if (!track?.title || !track?.artist) {
    return { ok: false, retryable: false, message: '缺少曲目标题或艺术家信息' };
  }
  const timestamp = track.startedAt || Math.floor(Date.now() / 1000);
  return callLastfm(
    'track.scrobble',
    {
      'artist[0]': track.artist,
      'track[0]': track.title,
      'timestamp[0]': timestamp,
      'album[0]': track.album || '',
      'duration[0]': track.durationSeconds ? Math.round(track.durationSeconds) : undefined,
      'mbid[0]': track.mbid || '',
    },
    ctx,
  );
}

export async function onLove(track, loved, ctx) {
  if (!track?.title || !track?.artist) {
    return { ok: false, retryable: false, message: '缺少曲目标题或艺术家信息' };
  }
  return callLastfm(
    loved ? 'track.love' : 'track.unlove',
    {
      artist: track.artist,
      track: track.title,
    },
    ctx,
  );
}
