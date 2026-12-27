// Podcast Search & RSS (QuickJS) Plugin for Musicoly
// Uses public iTunes Podcast Search API & RSS feeds (no API key required).

(function () {
  var SEARCH_URL = 'https://itunes.apple.com/search';

  function manifest() {
    return {
      id: 'podcast_itunes_rss_js',
      name: 'Podcasts 播客订阅 (iTunes & RSS)',
      version: '1.0.0',
      author: 'Musicoly Community',
      description: '免 Key 搜索全球播客（iTunes Podcast API），解析 RSS 订阅源并直接播放最新单集音频。',
      capabilities: ['search', 'getEpisodes', 'getStreamUrl', 'podcast'],
    };
  }

  function _decodeXmlEntities(str) {
    return String(str || '')
      .replace(/<!\[CDATA\[([\s\S]*?)\]\]>/g, '$1')
      .replace(/&amp;/g, '&')
      .replace(/&lt;/g, '<')
      .replace(/&gt;/g, '>')
      .replace(/&quot;/g, '"')
      .replace(/&#39;/g, "'")
      .trim();
  }

  function _extractTag(xml, tag) {
    var re = new RegExp('<' + tag + '[^>]*>([\\s\\S]*?)<\\/' + tag + '>', 'i');
    var m = xml.match(re);
    return m ? _decodeXmlEntities(m[1]) : '';
  }

  function _parseRssEpisodes(xml, podcastTitle, coverUrl) {
    var episodes = [];
    var itemRe = /<item[\s\S]*?<\/item>/gi;
    var items = String(xml || '').match(itemRe) || [];
    for (var i = 0; i < items.length && i < 30; i++) {
      var block = items[i];
      var encMatch = block.match(/<enclosure[^>]+url=["']([^"']+)["']/i);
      var audioUrl = encMatch ? encMatch[1] : '';
      if (!audioUrl) continue;
      episodes.push({
        id: _extractTag(block, 'guid') || audioUrl,
        title: _extractTag(block, 'title') || 'Episode ' + (i + 1),
        artist: podcastTitle || 'Podcast',
        album: podcastTitle || 'Podcast',
        coverUrl: coverUrl || '',
        streamUrl: audioUrl,
        url: audioUrl,
        durationText: _extractTag(block, 'itunes:duration'),
        pubDate: _extractTag(block, 'pubDate'),
        sourceId: 'podcast_itunes_rss_js',
        isPlayable: true,
        isPodcast: true,
      });
    }
    return episodes;
  }

  async function search(query, page) {
    var limit = 20;
    var q = encodeURIComponent(String(query || 'music').trim() || 'music');
    var url = SEARCH_URL + '?media=podcast&term=' + q + '&limit=' + limit;
    var resp = await pyroNet.get(url, { headers: { 'User-Agent': 'Musicoly/1.0' } });
    if (!resp || resp.statusCode !== 200) return [];
    var data = resp.data || (resp.body ? JSON.parse(resp.body) : {});
    var results = Array.isArray(data.results) ? data.results : [];
    return results.map(function (item) {
      return {
        id: String(item.collectionId || item.feedUrl || ''),
        title: String(item.collectionName || 'Unknown Podcast'),
        artist: String(item.artistName || 'Podcast'),
        album: String(item.primaryGenreName || 'Podcast'),
        coverUrl: item.artworkUrl600 || item.artworkUrl100 || '',
        feedUrl: item.feedUrl || '',
        url: item.feedUrl || '',
        sourceId: 'podcast_itunes_rss_js',
        tags: ['podcast'],
        isPlayable: false,
        isPodcast: true,
      };
    });
  }

  async function getEpisodes(podcast) {
    var feedUrl = typeof podcast === 'string' ? podcast : (podcast && (podcast.feedUrl || podcast.url));
    if (!feedUrl) return [];
    var resp = await pyroNet.get(feedUrl, { headers: { 'User-Agent': 'Musicoly/1.0' } });
    if (!resp || resp.statusCode !== 200 || !resp.body) return [];
    return _parseRssEpisodes(
      resp.body,
      podcast && podcast.title ? podcast.title : 'Podcast',
      podcast && podcast.coverUrl ? podcast.coverUrl : ''
    );
  }

  async function getStreamUrl(episodeOrPodcast) {
    if (!episodeOrPodcast) return '';
    if (typeof episodeOrPodcast === 'string') return episodeOrPodcast;
    if (episodeOrPodcast.streamUrl) return episodeOrPodcast.streamUrl;
    if (episodeOrPodcast.feedUrl) {
      var eps = await getEpisodes(episodeOrPodcast);
      return eps.length > 0 ? eps[0].streamUrl : '';
    }
    return episodeOrPodcast.url || '';
  }

  globalThis.manifest = manifest;
  globalThis.search = search;
  globalThis.getEpisodes = getEpisodes;
  globalThis.getStreamUrl = getStreamUrl;

  if (typeof module !== 'undefined' && module.exports) {
    module.exports = {
      manifest: manifest,
      search: search,
      getEpisodes: getEpisodes,
      getStreamUrl: getStreamUrl,
    };
  }
})();
