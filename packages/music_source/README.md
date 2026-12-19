# music_source

Music data source micro-package cluster for Musicoly, following the 5-layer Protocol-Hub-Driver-Connector-UI architecture.

## Structure

- `music_source_protocol` — Abstract contracts and domain entities (Track, Album, Artist, Playlist, Lyrics).
- `music_source_driver` — Source drivers (Subsonic, Spotify, YouTube, Local, etc.).
- `music_source_hub` — Scheduling hub and multi-source fallback engine.
- `music_source_connector` — ServiceInitializer glue assembly.
- `music_source_ui` — Platform settings and plugin management UI.
- `pyro_source_match` — Source matching utilities.

## Dependency Rules

`music_source_ui` / `music_source_connector` -> `music_source_hub` / `music_source_driver` -> `music_source_protocol` (one-way only; drivers must never depend on hub).
