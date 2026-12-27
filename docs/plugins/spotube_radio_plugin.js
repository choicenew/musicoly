// Spotube JS Standard Plugin (globalThis.SpotubePlugin)
// Powered by the open-source Radio Browser directory (https://www.radio-browser.info)
// Returns real, playable live audio streams in QuickJS.

(function () {
  var BASE_URL = 'https://de1.api.radio-browser.info/json/stations';
  var HEADERS = { 'User-Agent': 'Musicoly-SpotubeJS/1.0' };

  function _toTrack(item) {
    var streamUrl = item.url_resolved || item.url || '';
    return {
      id: String(item.stationuuid || streamUrl),
      name: String(item.name || 'Unknown Station').trim(),
      title: String(item.name || 'Unknown Station').trim(),
      artist: String(item.country || 'Live Radio').trim(),
      album: String(item.tags || 'Spotube Radio').split(',')[0].trim() || 'Live Radio',
      coverUrl: item.favicon || '',
      streamUrl: streamUrl,
      url: streamUrl,
      codec: item.codec || 'mp3',
      bitrate: Number(item.bitrate || 0),
      sourceId: 'spotube_radio_js',
      isPlayable: Boolean(streamUrl),
      isLive: true,
    };
  }

  globalThis.SpotubePlugin = {
    manifest: function () {
      return {
        id: 'spotube_radio_js',
        name: 'Spotube · 全球开放电台 (Real JS)',
        version: '1.0.0',
        author: 'Musicoly / Spotube JS',
        description: '真实遵循 Spotube JS (globalThis.SpotubePlugin) 规范的开放电台插件，免 Key 搜索并直连播放全球电台流。',
        capabilities: ['search', 'getStreamUrl', 'radio', 'Spotube JS'],
      };
    },

    search: async function (query, page) {
      var limit = 20;
      var offset = Math.max(0, (Number(page || 1) - 1) * limit);
      var q = encodeURIComponent(String(query || '').trim());
      var url = q
        ? BASE_URL + '/search?name=' + q + '&limit=' + limit + '&offset=' + offset + '&hidebroken=true&order=clickcount&reverse=true'
        : BASE_URL + '/topclick/' + limit + '?hidebroken=true';

      var resp = await pyroNet.get(url, { headers: HEADERS });
      if (!resp || resp.statusCode !== 200) return [];
      var list = resp.data || (resp.body ? JSON.parse(resp.body) : []);
      if (!Array.isArray(list)) return [];
      return list.filter(function (s) { return s && (s.url_resolved || s.url); }).map(_toTrack);
    },

    getStreamUrl: async function (track) {
      if (!track) return '';
      if (typeof track === 'string') return track;
      return track.streamUrl || track.url || '';
    },
  };

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = globalThis.SpotubePlugin;
  }
})();
