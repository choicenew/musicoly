/**
 * LRCLIB Synced Lyrics Plugin (JS) — Musicoly QuickJS Plugin
 *
 * Implements `manifest()` + `getLyrics(track)` / `scrapeLyrics(track)`.
 * Runs inside the QuickJS plugin sandbox; NOT built into Musicoly core.
 */

const LRCLIB_API = 'https://lrclib.net/api/get';

function manifest() {
  return {
    id: 'store_lrclib_lyrics',
    name: 'LRCLIB 同步歌词 (JS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: 'lyrics',
    runtime: 'pyro-js',
    description: '开源免 Key 同步歌词刮削插件，自动匹配 LRC 同步歌词与纯文本歌词。',
    capabilities: ['getLyrics', 'scrapeLyrics'],
  };
}

async function getLyrics(track) {
  if (!track || !track.title) return { ok: false, lrc: null, plain: null };
  const httpReq = globalThis.pyroNet && globalThis.pyroNet.request;
  if (!httpReq) return { ok: false, message: 'pyroNet unavailable', lrc: null, plain: null };

  const qs = [
    `track_name=${encodeURIComponent(track.title)}`,
    track.artist ? `artist_name=${encodeURIComponent(track.artist)}` : '',
    track.album ? `album_name=${encodeURIComponent(track.album)}` : '',
    track.durationSeconds ? `duration=${Math.round(track.durationSeconds)}` : '',
  ]
    .filter(Boolean)
    .join('&');

  try {
    const res = await httpReq({
      url: `${LRCLIB_API}?${qs}`,
      method: 'GET',
      headers: { 'User-Agent': 'Musicoly/1.0 (https://github.com/choicenew/musicoly)' },
    });
    const status = res.status || res.statusCode || 0;
    if (status < 200 || status >= 300) {
      return { ok: false, message: `HTTP ${status}`, lrc: null, plain: null };
    }
    const data = res.data || (typeof res.body === 'string' ? JSON.parse(res.body) : res.body);
    return {
      ok: true,
      lrc: (data && data.syncedLyrics) || null,
      plain: (data && data.plainLyrics) || null,
    };
  } catch (err) {
    return { ok: false, message: String((err && err.message) || err), lrc: null, plain: null };
  }
}

globalThis.manifest = manifest;
globalThis.getLyrics = getLyrics;
globalThis.scrapeLyrics = getLyrics;
if (typeof module !== 'undefined' && module.exports) {
  module.exports = { manifest, getLyrics, scrapeLyrics: getLyrics };
}
