# scrobbler

Listening history and scrobbling micro-package cluster for Musicoly, following the 5-layer Protocol-Hub-Driver-Connector-UI architecture.

## Structure

- `scrobbler_protocol` — Scrobble contracts and playback history entities.
- `scrobbler_driver` — Scrobbling drivers (ListenBrainz, Last.fm, HourlyHeatmap).
- `scrobbler_hub` — Scrobbling hub.
- `scrobbler_connector` — Dependency injection and service initialization glue.
- `scrobbler_ui` — Statistics charts and scrobbler settings UI.

## Dependency Rules

`scrobbler_ui` / `scrobbler_connector` -> `scrobbler_hub` / `scrobbler_driver` -> `scrobbler_protocol` (one-way only; drivers must never depend on hub).
