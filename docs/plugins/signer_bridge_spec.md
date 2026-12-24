# External Request Signer Bridge Specification (`pyroSigner`)

## Design & Compliance Boundary

The **Musicoly** main application is strictly neutral and **does NOT bundle, link, download, or implement**:
- Any third-party proprietary signing binaries or native modules
- Any platform-specific DRM, signature, or anti-bot algorithms
- Any hardcoded external signing endpoints or credentials

If a user-installed external JS plugin requires request signing via a user-provided HTTP signing service, it communicates through the generic, opt-in **`globalThis.pyroSigner`** bridge exposed by `JsPluginEngineService` (`SignerJsModule`).

---

## JS API (`globalThis.pyroSigner`)

### 1. Check availability
```js
const available = await globalThis.pyroSigner.isAvailable();
// false by default when no external endpoint is configured by the user
```

### 2. Sign a request
```js
const res = await globalThis.pyroSigner.sign({
  url: 'https://api.example.com/resource',
  method: 'POST',
  headers: { 'content-type': 'application/json' },
  body: JSON.stringify({ id: '123' }),
  ts_ms: Date.now(),
});

if (res.ok) {
  // Merge signed headers returned by the user's external signer service
  const signedHeaders = Object.assign({}, headers, res.headers);
} else {
  // Stable error codes: SIGNER_UNCONFIGURED | INVALID_REQUEST | UNAUTHORIZED | RATE_LIMITED | BUSY | SIGNER_UNAVAILABLE | SIGNER_ERROR
  console.warn(res.code, res.error, res.retry_after_seconds);
}
```

---

## Wire Contract (`POST /sign`)

Compatible with generic JSON request-signing services:

**Request:**
```json
{
  "url": "https://api.example.com/resource",
  "method": "POST",
  "headers": { "content-type": "application/json" },
  "body": "{...}",
  "ts_ms": 1789435000000
}
```

**Success Response (`2xx`):**
```json
{
  "ok": true,
  "headers": { "X-Custom-Signature": "..." },
  "device_id": "optional",
  "elapsed_ms": 6
}
```

**Error Response:**
```json
{
  "ok": false,
  "code": "RATE_LIMITED",
  "error": "Too many requests",
  "retry_after_seconds": 2
}
```

> **Note:** Musicoly passes `Authorization: Bearer <token>` only when explicitly configured by the user via `configureExternalSigner(endpoint: ..., token: ...)`. Tokens are never logged or written into playlist sync payloads.
