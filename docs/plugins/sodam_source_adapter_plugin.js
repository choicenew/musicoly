/**
 * SodaM Source Adapter Plugin (JS) — Musicoly QuickJS Classic Script
 *
 * Clean-room QuickJS adapter adopting conventions from `sodahub-org/sodam`:
 * - Explicit quality intent vs actual resolved quality (`requestedQuality`,
 *   `actualQuality`, `downgraded`) so the UI can show honest downgrade badges.
 * - `vocal` flag handling (`vocal === 2` indicates an instrumental track).
 * - Classic script format (NO ESM export) compatible with `flutter_js` QuickJS.
 * - Uses `globalThis.pyroNet.request` for all HTTP calls.
 */

(function () {
  var DEFAULT_BASE_URL = 'https://sodam-gateway.example.invalid/api';
  var QUALITY_RANK = {
    '128k': 1,
    standard: 1,
    '320k': 2,
    high: 2,
    lossless: 3,
    flac: 3,
    hires: 4,
    flac24bit: 4,
  };

  function _getConfig() {
    var cfg = (typeof globalThis !== 'undefined' && globalThis.__sodamConfig) || {};
    return {
      baseUrl: String(cfg.baseUrl || DEFAULT_BASE_URL).replace(/\/+$/, ''),
      preferredQuality: String(cfg.preferredQuality || 'lossless'),
      headers: cfg.headers && typeof cfg.headers === 'object' ? cfg.headers : {},
    };
  }

  function _buildHeaders() {
    var cfg = _getConfig();
    var out = {
      Accept: 'application/json',
      'User-Agent': 'Musicoly-SodaM-Adapter/1.0',
    };
    for (var k in cfg.headers) {
      if (Object.prototype.hasOwnProperty.call(cfg.headers, k)) {
        out[k] = String(cfg.headers[k]);
      }
    }
    return out;
  }

  function _parseBody(res) {
    if (!res) return null;
    if (res.data !== undefined && res.data !== null) return res.data;
    var body = res.body;
    if (typeof body === 'string') {
      try {
        return JSON.parse(body);
      } catch (_) {
        return null;
      }
    }
    return body || null;
  }

  function _isDowngraded(requested, actual) {
    var reqKey = String(requested || '').toLowerCase();
    var actKey = String(actual || '').toLowerCase();
    if (!QUALITY_RANK[reqKey] || !QUALITY_RANK[actKey]) return false;
    return QUALITY_RANK[actKey] < QUALITY_RANK[reqKey];
  }

  function _normalizeTrack(item) {
    if (!item || typeof item !== 'object') return null;
    var title = String(item.title || item.name || '').trim();
    if (!title) return null;
    var durationSec = Number(item.durationSeconds || item.duration || 0);
    if (durationSec > 10000) {
      durationSec = Math.round(durationSec / 1000);
    }
    var artist = '';
    if (typeof item.artist === 'string') {
      artist = item.artist.trim();
    } else if (Array.isArray(item.artists)) {
      artist = item.artists
        .map(function (a) {
          return typeof a === 'string' ? a : (a && a.name) || '';
        })
        .filter(Boolean)
        .join(', ');
    }
    return {
      id: String(item.id || item.trackId || ''),
      title: title,
      artist: artist,
      album: item.album ? String(item.album.name || item.album) : null,
      durationSeconds: durationSec > 0 ? Math.round(durationSec) : null,
      artworkUrl: item.artworkUrl || item.coverUrl || item.cover || null,
      vocal: typeof item.vocal === 'number' ? item.vocal : null,
      isInstrumental: item.vocal === 2,
      source: 'sodam',
    };
  }

  function manifest() {
    return {
      id: 'adapter_sodam_source',
      name: 'SodaM 音源适配器 (JS)',
      version: '1.0.0',
      author: 'Musicoly Community',
      category: 'source',
      runtime: 'pyro-js',
      description:
        '参考 sodahub-org/sodam 约定的 QuickJS 音源适配器，支持音质降档诚实提示（requested vs actual）与纯音乐（vocal=2）标记。',
      capabilities: ['search', 'getStreamUrl', 'getLyrics'],
      configSchema: [
        {
          key: 'baseUrl',
          label: 'SodaM 网关地址',
          type: 'string',
          required: true,
          placeholder: 'https://your-sodam-gateway.example.com/api',
        },
        {
          key: 'preferredQuality',
          label: '目标音质',
          type: 'string',
          required: false,
          placeholder: 'auto / standard / high / lossless / hires',
        },
      ],
    };
  }

  async function search(query, page) {
    var q = String(query || '').trim();
    if (!q) return [];
    var httpReq = globalThis.pyroNet && globalThis.pyroNet.request;
    if (typeof httpReq !== 'function') {
      throw new Error('pyroNet.request unavailable');
    }

    var cfg = _getConfig();
    var p = Number(page || 1) > 0 ? Math.floor(Number(page || 1)) : 1;
    var url =
      cfg.baseUrl +
      '/search?q=' +
      encodeURIComponent(q) +
      '&page=' +
      encodeURIComponent(String(p));

    var res = await httpReq({
      url: url,
      method: 'GET',
      headers: _buildHeaders(),
    });
    var status = (res && (res.status || res.statusCode)) || 0;
    if (status < 200 || status >= 300) {
      throw new Error('sodam search HTTP ' + status);
    }

    var payload = _parseBody(res);
    var items = [];
    if (Array.isArray(payload)) {
      items = payload;
    } else if (payload && typeof payload === 'object') {
      items = payload.tracks || payload.items || payload.songs || payload.data || [];
    }

    var out = [];
    for (var i = 0; i < items.length; i++) {
      var normalized = _normalizeTrack(items[i]);
      if (normalized) out.push(normalized);
    }
    return out;
  }

  async function getStreamUrl(track, quality) {
    if (!track || !track.id) {
      return { ok: false, url: '', message: 'Missing track.id' };
    }
    var httpReq = globalThis.pyroNet && globalThis.pyroNet.request;
    if (typeof httpReq !== 'function') {
      return { ok: false, url: '', message: 'pyroNet.request unavailable' };
    }

    var cfg = _getConfig();
    var requestedQuality = String(quality || cfg.preferredQuality || 'auto');
    var url =
      cfg.baseUrl +
      '/stream?id=' +
      encodeURIComponent(String(track.id)) +
      '&quality=' +
      encodeURIComponent(requestedQuality);

    try {
      var res = await httpReq({
        url: url,
        method: 'GET',
        headers: _buildHeaders(),
      });
      var status = (res && (res.status || res.statusCode)) || 0;
      if (status < 200 || status >= 300) {
        return { ok: false, url: '', message: 'sodam stream HTTP ' + status };
      }

      var data = _parseBody(res);
      var streamUrl =
        (data && (data.url || data.streamUrl || (data.data && data.data.url))) || '';
      if (!streamUrl) {
        return { ok: false, url: '', message: 'Empty stream URL from sodam adapter' };
      }

      var actualQuality = String(
        (data && (data.actualQuality || data.quality)) || requestedQuality
      );
      return {
        ok: true,
        url: String(streamUrl),
        requestedQuality: requestedQuality,
        actualQuality: actualQuality,
        quality: actualQuality,
        downgraded: _isDowngraded(requestedQuality, actualQuality),
        format: (data && data.format) || null,
        headers: (data && data.headers) || {},
      };
    } catch (err) {
      return {
        ok: false,
        url: '',
        message: String((err && err.message) || err),
      };
    }
  }

  async function getLyrics(track) {
    if (!track) return { ok: false, lrc: null, plain: null };
    // Match SodaM convention: vocal === 2 denotes instrumental tracks.
    if (track.vocal === 2 || track.isInstrumental === true) {
      return {
        ok: true,
        instrumental: true,
        lrc: null,
        plain: '纯音乐，请欣赏',
      };
    }

    var httpReq = globalThis.pyroNet && globalThis.pyroNet.request;
    if (typeof httpReq !== 'function') {
      return { ok: false, message: 'pyroNet.request unavailable', lrc: null, plain: null };
    }

    var cfg = _getConfig();
    var url = cfg.baseUrl + '/lyrics?id=' + encodeURIComponent(String(track.id || ''));

    try {
      var res = await httpReq({
        url: url,
        method: 'GET',
        headers: _buildHeaders(),
      });
      var status = (res && (res.status || res.statusCode)) || 0;
      if (status < 200 || status >= 300) {
        return { ok: false, message: 'HTTP ' + status, lrc: null, plain: null };
      }
      var data = _parseBody(res);
      var lrc = (data && (data.lrc || data.syncedLyrics || data.lyric)) || null;
      var plain = (data && (data.plain || data.plainLyrics)) || null;
      return {
        ok: Boolean(lrc || plain),
        instrumental: false,
        lrc: lrc ? String(lrc) : null,
        plain: plain ? String(plain) : null,
      };
    } catch (err) {
      return {
        ok: false,
        message: String((err && err.message) || err),
        lrc: null,
        plain: null,
      };
    }
  }

  globalThis.manifest = manifest;
  globalThis.search = search;
  globalThis.getStreamUrl = getStreamUrl;
  globalThis.getLyrics = getLyrics;

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = {
      manifest: manifest,
      search: search,
      getStreamUrl: getStreamUrl,
      getLyrics: getLyrics,
    };
  }
})();
