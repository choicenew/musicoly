/**
 * ListenBrainz Scrobbler (JS) — Musicoly QuickJS Plugin Template
 *
 * Implements standard `manifest()` + `onNowPlaying` / `onScrobble` / `onLove` hooks.
 * Runs inside the QuickJS plugin sandbox; NOT built into Musicoly core.
 */

const LB_SUBMIT_URL = 'https://api.listenbrainz.org/1/submit-listens';
const LB_FEEDBACK_URL = 'https://api.listenbrainz.org/1/feedback/recording-feedback';

export function manifest() {
  return {
    id: 'store_listenbrainz_scrobbler',
    name: 'ListenBrainz Scrobbler (JS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: 'scrobbler',
    runtime: 'pyro-js',
    description: '开源 ListenBrainz 听歌记录上报插件，使用 User Token 提交正在播放、历史记录与喜欢反馈。',
    capabilities: ['onNowPlaying', 'onScrobble', 'onLove'],
    scrobbleRule: {
      minPercent: 0.5,
      maxSeconds: 240,
      minTrackSeconds: 30,
    },
    configSchema: [
      {
        key: 'userToken',
        label: 'ListenBrainz User Token',
        type: 'secret',
        required: true,
        placeholder: '在 listenbrainz.org/settings/ 获取',
      },
      {
        key: 'endpoint',
        label: '自定义 API 地址（可选）',
        type: 'string',
        required: false,
        placeholder: 'https://api.listenbrainz.org',
      },
    ],
  };
}

function getEndpoint(ctx, defaultUrl) {
  const custom = ctx?.config?.endpoint?.trim();
  if (!custom) return defaultUrl;
  const base = custom.replace(/\/+$/, '');
  if (defaultUrl.includes('recording-feedback')) {
    return `${base}/1/feedback/recording-feedback`;
  }
  return `${base}/1/submit-listens`;
}

function buildTrackMetadata(track) {
  const metadata = {
    artist_name: track.artist,
    track_name: track.title,
  };
  if (track.album) metadata.release_name = track.album;
  const additional = {
    media_player: 'Musicoly',
  };
  if (track.durationSeconds) {
    additional.duration_ms = Math.round(track.durationSeconds * 1000);
  }
  if (track.mbid) {
    additional.recording_mbid = track.mbid;
  }
  metadata.additional_info = additional;
  return metadata;
}

async function postJson(url, payload, ctx) {
  const token = ctx?.config?.userToken?.trim();
  if (!token) {
    return { ok: false, retryable: false, message: '缺少 ListenBrainz User Token' };
  }

  try {
    const res = await ctx.http.request({
      url,
      method: 'POST',
      headers: {
        Authorization: `Token ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(payload),
    });

    if (res.status >= 200 && res.status < 300) {
      return { ok: true };
    }
    return {
      ok: false,
      retryable: res.status >= 500 || res.status === 429,
      message: `ListenBrainz API error: HTTP ${res.status}`,
    };
  } catch (err) {
    ctx?.log?.warn?.(`[ListenBrainz] Request failed: ${err?.message || err}`);
    return { ok: false, retryable: true, message: String(err?.message || err) };
  }
}

export async function onNowPlaying(track, ctx) {
  if (!track?.title || !track?.artist) {
    return { ok: false, retryable: false, message: '缺少曲目标题或艺术家信息' };
  }
  return postJson(
    getEndpoint(ctx, LB_SUBMIT_URL),
    {
      listen_type: 'playing_now',
      payload: [{ track_metadata: buildTrackMetadata(track) }],
    },
    ctx,
  );
}

export async function onScrobble(track, ctx) {
  if (!track?.title || !track?.artist) {
    return { ok: false, retryable: false, message: '缺少曲目标题或艺术家信息' };
  }
  const listenedAt = track.startedAt || Math.floor(Date.now() / 1000);
  return postJson(
    getEndpoint(ctx, LB_SUBMIT_URL),
    {
      listen_type: 'single',
      payload: [
        {
          listened_at: listenedAt,
          track_metadata: buildTrackMetadata(track),
        },
      ],
    },
    ctx,
  );
}

export async function onLove(track, loved, ctx) {
  if (!track?.mbid) {
    return { ok: false, retryable: false, message: 'ListenBrainz 喜欢反馈需要 recording_mbid' };
  }
  return postJson(
    getEndpoint(ctx, LB_FEEDBACK_URL),
    {
      recording_mbid: track.mbid,
      score: loved ? 1 : 0,
    },
    ctx,
  );
}
