/**
 * music-lib Source Adapter Plugin (JS) — Musicoly QuickJS Classic Script
 *
 * Clean-room QuickJS adapter modeled on the `guohuiyuan/music-lib` JSON schema
 * (`Song`: { id, name, artist, album, album_id, duration, size, bitrate, source,
 *  url, ext, cover, link, extra, is_invalid, is_vip }) and provider interface
 * (`Search`, `GetDownloadURL`/`GetStreamUrl`, `GetLyrics`, `Parse`).
 *
 * Runs as a classic script in Musicoly's `flutter_js` QuickJS sandbox (NO ESM export).
 * Uses `globalThis.pyroNet.request` for network calls against a user-configured
 * HTTP gateway implementing the `music-lib` REST shape.
 */

(function () {
  var DEFAULT_BASE_URL = 'https://music-lib.example.invalid/api';
  var QUALITY_LADDER = ['320k', '128k', 'flac', 'flac24bit'];

  function _getConfig() {
    var cfg = (typeof globalThis !== 'undefined' && globalThis.__musicLibConfig) || {};
    return {
      baseUrl: String(cfg.baseUrl || DEFAULT_BASE_URL).replace(/\/+$/, ''),
      source: cfg.source ? String(cfg.source) : 'auto',
      quality: cfg.quality ? String(cfg.quality) : '320k',
      headers: cfg.headers && typeof cfg.headers === 'object' ? cfg.headers : {},
    };
  }

  function _buildHeaders(extra) {
    var cfg = _getConfig();
    var out = {
      Accept: 'application/json',
      'User-Agent': 'Musicoly-MusicLib-Adapter/1.0',
    };
    var k;
    for (k in cfg.headers) {
      if (Object.prototype.hasOwnProperty.call(cfg.headers, k)) {
        out[k] = String(cfg.headers[k]);
      }
    }
    if (extra && typeof extra === 'object') {
      for (k in extra) {
        if (Object.prototype.hasOwnProperty.call(extra, k)) {
          out[k] = String(extra[k]);
        }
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

  function _normalizeSong(song) {
    if (!song || typeof song !== 'object') return null;
    var durationSec = Number(song.duration || song.durationSeconds || 0);
    if (durationSec > 10000) {
      durationSec = Math.round(durationSec / 1000);
    }
    var title = String(song.name || song.title || '').trim();
    if (!title) return null;
    return {
      id: String(song.id || song.mid || ''),
      title: title,
      artist: String(song.artist || song.singer || '').trim(),
      album: song.album ? String(song.album) : null,
      albumId: song.album_id ? String(song.album_id) : null,
      durationSeconds: durationSec > 0 ? Math.round(durationSec) : null,
      artworkUrl: song.cover || song.pic || song.artworkUrl || null,
      url: song.url || null,
      format: song.ext || null,
      bitrate: typeof song.bitrate === 'number' ? song.bitrate : null,
      size: typeof song.size === 'number' ? song.size : null,
      source: song.source || 'music-lib',
      link: song.link || null,
      isVip: Boolean(song.is_vip),
      isInvalid: Boolean(song.is_invalid),
      extra: song.extra && typeof song.extra === 'object' ? song.extra : {},
    };
  }

  function _attemptOrder(preferred) {
    var order = [];
    if (preferred) order.push(String(preferred));
    for (var i = 0; i < QUALITY_LADDER.length; i++) {
      if (order.indexOf(QUALITY_LADDER[i]) === -1) {
        order.push(QUALITY_LADDER[i]);
      }
    }
    return order;
  }

  function manifest() {
    return {
      id: 'adapter_music_lib',
      name: 'music-lib 多源适配器 (JS)',
      version: '1.0.0',
      author: 'Musicoly Community',
      category: 'source',
      runtime: 'pyro-js',
      description:
        '参考 guohuiyuan/music-lib 统一 Song/Provider 接口的 QuickJS 适配器，支持多平台搜索、质量阶梯取链与歌词获取。',
      capabilities: ['search', 'getStreamUrl', 'getLyrics', 'parseLink'],
      supportedSources: [
        'netease',
        'qq',
        'kugou',
        'kuwo',
        'migu',
        'qianqian',
        'soda',
        'fivesing',
        'jamendo',
        'joox',
        'bilibili',
      ],
      configSchema: [
        {
          key: 'baseUrl',
          label: 'music-lib 网关地址',
          type: 'string',
          required: true,
          placeholder: 'https://your-music-lib-gateway.example.com/api',
        },
        {
          key: 'source',
          label: '指定平台 (可选)',
          type: 'string',
          required: false,
          placeholder: 'auto / netease / qq / kugou / kuwo ...',
        },
        {
          key: 'quality',
          label: '首选音质',
          type: 'string',
          required: false,
          placeholder: '320k / 128k / flac / flac24bit',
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
      '/search?keyword=' +
      encodeURIComponent(q) +
      '&page=' +
      encodeURIComponent(String(p)) +
      '&source=' +
      encodeURIComponent(cfg.source);

    var res = await httpReq({
      url: url,
      method: 'GET',
      headers: _buildHeaders(),
    });
    var status = (res && (res.status || res.statusCode)) || 0;
    if (status < 200 || status >= 300) {
      throw new Error('music-lib search HTTP ' + status);
    }

    var payload = _parseBody(res);
    var list = [];
    if (Array.isArray(payload)) {
      list = payload;
    } else if (payload && typeof payload === 'object') {
      list = payload.songs || payload.items || payload.tracks || payload.data || [];
    }

    var out = [];
    for (var i = 0; i < list.length; i++) {
      var normalized = _normalizeSong(list[i]);
      if (normalized && !normalized.isInvalid) {
        out.push(normalized);
      }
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
    var source = track.source || cfg.source;
    var qualities = _attemptOrder(quality || cfg.quality);
    var lastError = null;

    for (var i = 0; i < qualities.length; i++) {
      var q = qualities[i];
      var url =
        cfg.baseUrl +
        '/url?id=' +
        encodeURIComponent(String(track.id)) +
        '&source=' +
        encodeURIComponent(String(source)) +
        '&quality=' +
        encodeURIComponent(q);

      try {
        var res = await httpReq({
          url: url,
          method: 'GET',
          headers: _buildHeaders(),
        });
        var status = (res && (res.status || res.statusCode)) || 0;
        if (status < 200 || status >= 300) {
          lastError = 'HTTP ' + status;
          continue;
        }
        var data = _parseBody(res);
        var streamUrl =
          (data && (data.url || data.streamUrl || (data.data && data.data.url))) || '';
        if (streamUrl) {
          return {
            ok: true,
            url: String(streamUrl),
            quality: String((data && data.quality) || q),
            format: (data && (data.ext || data.format)) || track.format || null,
            bitrate: (data && data.bitrate) || track.bitrate || null,
            headers: (data && data.headers) || {},
            source: String(source),
          };
        }
      } catch (err) {
        lastError = String((err && err.message) || err);
      }
    }

    return {
      ok: false,
      url: '',
      message: lastError || 'No playable URL returned from music-lib adapter',
    };
  }

  async function getLyrics(track) {
    if (!track || (!track.id && !track.title)) {
      return { ok: false, lrc: null, plain: null };
    }
    var httpReq = globalThis.pyroNet && globalThis.pyroNet.request;
    if (typeof httpReq !== 'function') {
      return { ok: false, message: 'pyroNet.request unavailable', lrc: null, plain: null };
    }

    var cfg = _getConfig();
    var source = track.source || cfg.source;
    var url =
      cfg.baseUrl +
      '/lyrics?id=' +
      encodeURIComponent(String(track.id || '')) +
      '&source=' +
      encodeURIComponent(String(source)) +
      (track.title ? '&title=' + encodeURIComponent(String(track.title)) : '');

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
      var lrc =
        (data && (data.lrc || data.syncedLyrics || data.lyric || (data.data && data.data.lrc))) ||
        null;
      var plain = (data && (data.plain || data.plainLyrics)) || null;
      return {
        ok: Boolean(lrc || plain),
        lrc: lrc ? String(lrc) : null,
        plain: plain ? String(plain) : null,
        source: String(source),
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

  async function parseLink(link) {
    var raw = String(link || '').trim();
    if (!raw) return null;
    var httpReq = globalThis.pyroNet && globalThis.pyroNet.request;
    if (typeof httpReq !== 'function') return null;
    var cfg = _getConfig();
    var res = await httpReq({
      url: cfg.baseUrl + '/parse?link=' + encodeURIComponent(raw),
      method: 'GET',
      headers: _buildHeaders(),
    });
    var status = (res && (res.status || res.statusCode)) || 0;
    if (status < 200 || status >= 300) return null;
    var data = _parseBody(res);
    return _normalizeSong(data && data.song ? data.song : data);
  }

  globalThis.manifest = manifest;
  globalThis.search = search;
  globalThis.getStreamUrl = getStreamUrl;
  globalThis.getLyrics = getLyrics;
  globalThis.parseLink = parseLink;

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = {
      manifest: manifest,
      search: search,
      getStreamUrl: getStreamUrl,
      getLyrics: getLyrics,
      parseLink: parseLink,
    };
  }
})();
