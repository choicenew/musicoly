// Telegram Private Channel / Bot Audio Source (QuickJS) Plugin for Musicoly
// Inspired by abn3li/TeleMusic — turns your own private Telegram channel into
// a personal cloud music library using the official Telegram Bot API.
//
// Configuration (pass via globalThis.pyroPluginConfig):
//   botToken: Telegram Bot token from @BotFather (bot must be added to your channel)
//   chatId:   Optional channel @username or numeric chat_id

(function () {
  function _getConfig() {
    return (globalThis.pyroPluginConfig && globalThis.pyroPluginConfig.telegram) || {};
  }

  function _apiUrl(token, method) {
    return 'https://api.telegram.org/bot' + token + '/' + method;
  }

  function manifest() {
    return {
      id: 'telegram_channel_js',
      name: 'Telegram 私有频道云曲库 (JS)',
      version: '1.0.0',
      author: 'Musicoly Community (inspired by TeleMusic)',
      description: '通过 Telegram Bot API 读取私有频道/群组中的音频文件，把你的 Telegram 变成免服务器个人云音乐库。',
      capabilities: ['search', 'getStreamUrl', 'cloud', 'telegram'],
    };
  }

  function _extractAudio(msg, token) {
    if (!msg) return null;
    var audio = msg.audio || msg.document;
    if (!audio || !audio.file_id) return null;
    var mime = String(audio.mime_type || '');
    if (msg.document && mime && mime.indexOf('audio/') !== 0) return null;

    var title = audio.title || audio.file_name || ('Telegram Audio ' + (msg.message_id || ''));
    var artist = audio.performer || (msg.chat && msg.chat.title) || 'Telegram Channel';
    return {
      id: String(audio.file_id),
      title: String(title).trim(),
      artist: String(artist).trim(),
      album: String((msg.chat && msg.chat.title) || 'Telegram'),
      durationMs: Number(audio.duration || 0) * 1000,
      fileId: String(audio.file_id),
      sourceId: 'telegram_channel_js',
      isPlayable: Boolean(token),
    };
  }

  async function search(query, page) {
    var cfg = _getConfig();
    var token = String(cfg.botToken || '').trim();
    if (!token) {
      return [];
    }

    var resp = await pyroNet.get(_apiUrl(token, 'getUpdates?limit=100'));
    if (!resp || resp.statusCode !== 200) return [];
    var data = resp.data || (resp.body ? JSON.parse(resp.body) : {});
    var updates = Array.isArray(data.result) ? data.result : [];
    var q = String(query || '').trim().toLowerCase();
    var targetChat = String(cfg.chatId || '').trim();
    var tracks = [];

    for (var i = 0; i < updates.length; i++) {
      var u = updates[i];
      var msg = u.channel_post || u.message;
      if (!msg) continue;
      if (targetChat && msg.chat && String(msg.chat.id) !== targetChat && ('@' + msg.chat.username) !== targetChat) {
        continue;
      }
      var track = _extractAudio(msg, token);
      if (!track) continue;
      if (q && track.title.toLowerCase().indexOf(q) === -1 && track.artist.toLowerCase().indexOf(q) === -1) {
        continue;
      }
      tracks.push(track);
    }

    return tracks;
  }

  async function getStreamUrl(track) {
    var cfg = _getConfig();
    var token = String(cfg.botToken || '').trim();
    var fileId = typeof track === 'string' ? track : (track && (track.fileId || track.id));
    if (!token || !fileId) return '';

    var resp = await pyroNet.get(_apiUrl(token, 'getFile?file_id=' + encodeURIComponent(fileId)));
    if (!resp || resp.statusCode !== 200) return '';
    var data = resp.data || (resp.body ? JSON.parse(resp.body) : {});
    var filePath = data.result && data.result.file_path;
    if (!filePath) return '';
    return 'https://api.telegram.org/file/bot' + token + '/' + filePath;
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
