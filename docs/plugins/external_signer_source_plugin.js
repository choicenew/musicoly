/**
 * External Signer Source Plugin Template (JS) — Musicoly QuickJS Plugin
 *
 * Ready-to-load classic script demonstrating how an external JS plugin can
 * optionally call `globalThis.pyroSigner` without embedding any signing logic
 * or third-party binaries inside the Musicoly main app.
 */

function manifest() {
  return {
    id: 'external_signer_source_template',
    name: '外部签名桥接音源插件 (JS)',
    version: '1.0.0',
    author: 'Musicoly Community',
    category: 'source',
    runtime: 'pyro-js',
    description: '通用 JS 插件模板：通过 globalThis.pyroSigner 调用外部签名服务，不侵入主 App。',
    capabilities: ['search', 'getStreamUrl', 'signerBridge'],
  };
}

async function signedFetch(url, method, headers, body) {
  var reqHeaders = Object.assign({ 'content-type': 'application/json' }, headers || {});
  if (globalThis.pyroSigner && (await globalThis.pyroSigner.isAvailable())) {
    var sig = await globalThis.pyroSigner.sign({
      url: url,
      method: method || 'GET',
      headers: reqHeaders,
      body: body,
      ts_ms: Date.now(),
    });
    if (sig && sig.ok && sig.headers) {
      reqHeaders = Object.assign({}, reqHeaders, sig.headers);
    }
  }
  if (!globalThis.pyroNet || !globalThis.pyroNet.request) {
    return { status: 0, ok: false, data: null };
  }
  return globalThis.pyroNet.request({
    url: url,
    method: method || 'GET',
    headers: reqHeaders,
    body: body,
  });
}

async function search(query, page) {
  return [];
}

async function getStreamUrl(track) {
  if (!track || !track.url) return null;
  return { url: track.url };
}

globalThis.manifest = manifest;
globalThis.search = search;
globalThis.getStreamUrl = getStreamUrl;
globalThis.signedFetch = signedFetch;
if (typeof module !== 'undefined' && module.exports) {
  module.exports = { manifest: manifest, search: search, getStreamUrl: getStreamUrl, signedFetch: signedFetch };
}
