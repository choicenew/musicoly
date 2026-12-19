# lyric

Lyric subsystem micro-package cluster for Musicoly, following the 5-layer Protocol-Hub-Driver-Connector-UI architecture.

## Structure

- `lyric_protocol` — Word-by-word and line-by-line lyric entities and contracts.
- `lyric_driver` — LRC and TTML parsing drivers.
- `lyric_hub` — Lyric hub with LRU caching.
- `lyric_connector` — Dependency injection and service initialization glue.
- `lyric_ui` — Word-by-word animated lyrics and pinned floating lyric window UI.

## Dependency Rules

`lyric_ui` / `lyric_connector` -> `lyric_hub` / `lyric_driver` -> `lyric_protocol` (one-way only; drivers must never depend on hub).
