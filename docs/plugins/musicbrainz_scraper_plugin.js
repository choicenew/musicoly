/**
 * MusicBrainz / Cover Art Archive Scraper (JS) — Musicoly QuickJS Plugin
 *
 * Implements `manifest()` + `scrapeMetadata(query)` using `pyroNet`.
 * Runs inside the QuickJS plugin sandbox; NOT built into Musicoly core.
 */

const MB_API = 'https://musicbrainz.org/ws/2/recording/';
const CAA_API = 'https://coverartarchive.org/release/';

function manifest() {
  return {
    id: 'store_musicbrainz_scraper',
    name: 'MusicBrainz / CoverArt 刮削 (JS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: 'scraper',
    runtime: 'pyro-js',
    description: '开源免 Key 音乐元信息与专辑封面刮削插件（MusicBrainz + Cover Art Archive）。',
    capabilities: ['scrapeMetadata', 'getArtwork'],
  };
}

async function scrapeMetadata(query) {
  const title = (query && query.title) || (typeof query === 'string' ? query : '');
  const artist = (query && query.artist) || '';
  if (!title) return { ok: false, items: [] };

  const httpReq = globalThis.pyroNet && globalThis.pyroNet.request;
  if (!httpReq) return { ok: false, message: 'pyroNet unavailable', items: [] };

  const lucene = artist ? `recording:"${title}" AND artist:"${artist}"` : `recording:"${title}"`;
  const url = `${MB_API}?query=${encodeURIComponent(lucene)}&fmt=json&limit=5`;

  try {
    const res = await httpReq({
      url,
      method: 'GET',
      headers: { 'User-Agent': 'Musicoly/1.0 (https://github.com/choicenew/musicoly)' },
    });
    const data = res.data || (typeof res.body === 'string' ? JSON.parse(res.body) : res.body);
    const recordings = (data && data.recordings) || [];
    const items = recordings.map((rec) => {
      const release = rec.releases && rec.releases[0];
      const releaseId = release && release.id;
      return {
        mbid: rec.id,
        title: rec.title,
        artist: (rec['artist-credit'] || []).map((a) => a.name).join(', '),
        album: release ? release.title : '',
        date: release ? release.date : '',
        durationMs: rec.length || null,
        artworkUrl: releaseId ? `${CAA_API}${releaseId}/front-500` : null,
      };
    });
    return { ok: true, items };
  } catch (err) {
    return { ok: false, message: String((err && err.message) || err), items: [] };
  }
}

globalThis.manifest = manifest;
globalThis.scrapeMetadata = scrapeMetadata;
if (typeof module !== 'undefined' && module.exports) {
  module.exports = { manifest, scrapeMetadata };
}
