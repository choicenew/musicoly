# pyro_lx_music_driver

Standalone LX Music (洛雪音乐) Driver package implementing `SourceExecutor` from `pyro_fetch_protocol` via `JsRuntimeCore` and `LxMusicAdapterModule`.

## Features

- `LxMusicSourceExecutor`: Implements `SourceExecutor` with isolated `JsRuntimeCore` instances and automatic `LxMusicAdapterModule` registration.
- `LxMusicAdapterModule`: Injects `globalThis.lx` (`EVENT_NAMES`, `version`, `env`, `currentScriptInfo`, `request`, `on`, `send`, `utils.crypto.md5`, `utils.buffer.from/toString`) into `JsRuntimeCore`.

## Usage

```dart
import 'package:pyro_lx_music_driver/pyro_lx_music_driver.dart';

final executor = LxMusicSourceExecutor();
await executor.preheatSource(source);
final result = await executor.invokeLxRequest(source, {
  'source': 'kw',
  'action': 'musicUrl',
  'info': {'musicInfo': {'songmid': '123'}},
});
```
