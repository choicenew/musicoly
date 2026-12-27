// Radio Browser (QuickJS) Plugin for Musicoly
// Free, open-source community internet radio directory (https://www.radio-browser.info)
// Returns real, playable open radio streams (MP3 / AAC / OGG).

(function () {
  var BASE_URL = 'https://de1.api.radio-browser.info/json/stations';
  var HEADERS = { 'User-Agent': 'Musicoly/1.0' };

  function manifest() {
    return {
      id: 'radio_browser_js',
      name: 'Radio Browser 全球开放电台 (JS)',
      version: '1.0.0',
      author: 'Musicoly Community',
      description: '免 Key 接入全球开放电台目录（radio-browser.info），搜索并直接播放真实电台音频流。',
      capabilities: ['search', 'getStreamUrl', 'radio'],
    };
  }

  function _normalizeStation(item) {
    var streamUrl = item.url_resolved || item.url || '';
    return {
      id: String(item.stationuuid || streamUrl),
      title: String(item.name || 'Unknown Station').trim(),
      artist: String(item.country || 'Internet Radio').trim(),
      album: String(item.tags || 'Live Radio').split(',')[0].trim() || 'Live Radio',
      coverUrl: item.favicon || '',
      streamUrl: streamUrl,
      url: streamUrl,
      codec: item.codec || 'stream',
      bitrate: Number(item.bitrate || 0),
      sourceId: 'radio_browser_js',
      isPlayable: Boolean(streamUrl),
      isLive: true,
    };
  }

  async function search(query, page) {
    var limit = 20;
    var offset = Math.max(0, (Number(page || 1) - 1) * limit);
    var encoded = encodeURIComponent(String(query || '').trim());
    var url = encoded
      ? BASE_URL + '/search?name=' + encoded + '&limit=' + limit + '&offset=' + offset + '&hidebroken=true&order=clickcount&reverse=true'
      : BASE_URL + '/topclick/' + limit + '?hidebroken=true';

    var resp = await pyroNet.get(url, { headers: HEADERS });
    if (!resp || resp.statusCode !== 200) {
      return [];
    }
    var list = resp.data || (resp.body ? JSON.parse(resp.body) : []);
    if (!Array.isArray(list)) return [];
    return list.filter(function (s) { return s && (s.url_resolved || s.url); }).map(_normalizeStation);
  }

  async function getStreamUrl(track) {
    if (!track) return '';
    if (typeof track === 'string') return track;
    return track.streamUrl || track.url || '';
  }

  globalThis.manifest = manifest;
  globalThis.search = search;
  globalThis.getStreamUrl = getStreamUrl;

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = {
      manifest: manifest,
      search: search,
      getStreamUrl: getStreamUrl,
    };
  }
})();
