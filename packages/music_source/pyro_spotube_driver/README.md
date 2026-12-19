# pyro_spotube_driver

Independent Spotube JavaScript plugin driver implementing `SourceExecutor` on top of `pyro_js_plugin_core`.

## Overview

- `SpotubeAdapterModule`: Bridges `globalThis.SpotubePlugin` and `module.exports` inside `JsRuntimeCore`.
- `SpotubeSourceExecutor`: Implements `SourceExecutor` from `pyro_fetch_protocol`, composing `JsRuntimeCore` and `SpotubeAdapterModule` to execute Spotube JS plugins and return strongly-typed `MediaEntity` models via `MediaEntityMapper`.

## Usage

```dart
final executor = SpotubeSourceExecutor();
await executor.preheatSource(source);
final results = await executor.search(source, 'lofi', 1);
await executor.dispose();
```
