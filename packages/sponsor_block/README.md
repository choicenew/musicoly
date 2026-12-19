# sponsor_block

SponsorBlock ad and sponsor segment skipping micro-package cluster for Musicoly, following the 5-layer Protocol-Hub-Driver-Connector-UI architecture.

## Structure

- `sponsor_block_protocol` — Sponsor segment entities and contracts.
- `sponsor_block_driver` — YouTube SponsorBlock API driver.
- `sponsor_block_hub` — SponsorBlock hub.
- `sponsor_block_connector` — Dependency injection and service initialization glue.
- `sponsor_block_ui` — Segment configuration and skip preferences UI.

## Dependency Rules

`sponsor_block_ui` / `sponsor_block_connector` -> `sponsor_block_hub` / `sponsor_block_driver` -> `sponsor_block_protocol` (one-way only; drivers must never depend on hub).
