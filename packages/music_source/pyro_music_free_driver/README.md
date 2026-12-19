# pyro_music_free_driver

Standalone MusicFree CommonJS plugin driver implementing `SourceExecutor` for the Pyro Fetch Protocol.

## Features
- Combines `JsRuntimeCore` from `pyro_js_plugin_core` with `MusicFreeAdapterModule`.
- Provides CommonJS shims (`module`, `exports`, `require('axios')`, `require('crypto-js')`).
- Exposes `MusicFreeSourceExecutor` implementing `SourceExecutor`, mapping `module.exports.search` results to `List<MediaEntity>`.
