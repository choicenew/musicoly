# player_effects

Audio effects and DSP micro-package cluster for Musicoly, following the 5-layer Protocol-Hub-Driver-Connector-UI architecture.

## Structure

- `player_effects_protocol` — Audio effect and DSP contracts.
- `player_effects_driver` — 10-band equalizer, Bass Boost, AI vocal removal, and 3D spatial audio drivers.
- `player_effects_hub` — Effects management hub.
- `player_effects_connector` — Dependency injection and service initialization glue.
- `player_effects_ui` — Effects control panel and canvas particle animation UI.

## Dependency Rules

`player_effects_ui` / `player_effects_connector` -> `player_effects_hub` / `player_effects_driver` -> `player_effects_protocol` (one-way only; drivers must never depend on hub).
