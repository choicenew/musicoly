/**
 * Discord Rich Presence (JS) — Musicoly QuickJS Plugin Template
 *
 * Implements standard `manifest()` + `onNowPlaying` / `onScrobble` / `onLove` hooks
 * plus optional `onPause` / `onStop` lifecycle hooks for presence cleanup.
 * Runs inside the QuickJS plugin sandbox; NOT built into Musicoly core.
 */

export function manifest() {
  return {
    id: 'store_discord_rpc',
    name: 'Discord Rich Presence (JS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: 'scrobbler',
    runtime: 'pyro-js',
    description: '将当前播放曲目、专辑封面与 Listening 状态同步到 Discord 个人资料。',
    capabilities: ['onNowPlaying', 'onScrobble', 'onLove', 'onPause', 'onStop'],
    configSchema: [
      {
        key: 'clientId',
        label: 'Discord Application Client ID',
        type: 'string',
        required: true,
        placeholder: '在 Discord Developer Portal 创建应用后填入',
      },
      {
        key: 'showArtwork',
        label: '显示专辑封面',
        type: 'boolean',
        default: true,
      },
      {
        key: 'showButton',
        label: '显示 Listening 按钮',
        type: 'boolean',
        default: true,
      },
    ],
  };
}

function buildPresencePayload(track, ctx, statusHint) {
  const showArtwork = ctx?.config?.showArtwork !== false;
  const showButton = ctx?.config?.showButton !== false;
  const nowSec = Math.floor(Date.now() / 1000);
  const start = track.startedAt || nowSec;
  const duration = track.durationSeconds ? Math.round(track.durationSeconds) : 0;

  const payload = {
    type: 2, // Listening
    details: track.title || 'Unknown Track',
    state: statusHint ? `${track.artist || 'Unknown Artist'} · ${statusHint}` : (track.artist || 'Unknown Artist'),
    timestamps: duration > 0 ? { start, end: start + duration } : { start },
  };

  if (showArtwork) {
    payload.assets = {
      large_image: track.artworkUrl || 'musicoly_logo',
      large_text: track.album || 'Musicoly',
    };
  }

  if (showButton) {
    payload.buttons = [
      {
        label: 'Listening on Musicoly',
        url: 'https://github.com/choicenew/musicoly',
      },
    ];
  }

  return payload;
}

export async function onNowPlaying(track, ctx) {
  if (!ctx?.rpc?.update) {
    return { ok: false, retryable: false, message: '当前平台或宿主未提供 RPC 桥接能力' };
  }
  try {
    await ctx.rpc.update(buildPresencePayload(track, ctx));
    return { ok: true };
  } catch (err) {
    ctx?.log?.warn?.(`[DiscordRPC] onNowPlaying failed: ${err?.message || err}`);
    return { ok: false, retryable: true, message: String(err?.message || err) };
  }
}

export async function onScrobble(track, ctx) {
  // Discord RPC updates continuously via onNowPlaying; keep hook implemented for contract compliance.
  return onNowPlaying(track, ctx);
}

export async function onLove(track, loved, ctx) {
  if (!ctx?.rpc?.update) return { ok: true };
  try {
    await ctx.rpc.update(buildPresencePayload(track, ctx, loved ? '已喜欢' : undefined));
    return { ok: true };
  } catch (err) {
    ctx?.log?.warn?.(`[DiscordRPC] onLove failed: ${err?.message || err}`);
    return { ok: false, retryable: false, message: String(err?.message || err) };
  }
}

export async function onPause(track, ctx) {
  if (!ctx?.rpc?.update) return { ok: true };
  try {
    const payload = buildPresencePayload(track, ctx, '已暂停');
    delete payload.timestamps;
    await ctx.rpc.update(payload);
    return { ok: true };
  } catch (err) {
    ctx?.log?.warn?.(`[DiscordRPC] onPause failed: ${err?.message || err}`);
    return { ok: false, retryable: false, message: String(err?.message || err) };
  }
}

export async function onStop(ctx) {
  if (!ctx?.rpc?.clear) return { ok: true };
  try {
    await ctx.rpc.clear();
    return { ok: true };
  } catch (err) {
    ctx?.log?.warn?.(`[DiscordRPC] onStop failed: ${err?.message || err}`);
    return { ok: false, retryable: false, message: String(err?.message || err) };
  }
}
