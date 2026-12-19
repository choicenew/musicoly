# audio_player

Audio player micro-package cluster for Musicoly, following the 5-layer Protocol-Hub-Driver-Connector-UI architecture.

## Structure

- `audio_player_protocol` — Player state, playback contracts, and DSP effect interfaces.
- `audio_player_driver` — Audio playback drivers (JustAudio, AmbientMixer, QualityManager).
- `audio_player_hub` — Playback hub and queue scheduling.
- `audio_player_connector` — Dependency injection and service initialization glue.
- `audio_player_ui` — Fullscreen player, mini floating player, and waveform progress bar UI.

## Dependency Rules

`audio_player_ui` / `audio_player_connector` -> `audio_player_hub` / `audio_player_driver` -> `audio_player_protocol` (one-way only; drivers must never depend on hub).
