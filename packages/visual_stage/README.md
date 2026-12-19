# visual_stage

Visual stage and audio visualizer micro-package cluster for Musicoly, following the 5-layer Protocol-Hub-Driver-Connector-UI architecture.

## Structure

- `visual_stage_protocol` — Visualizer and stage rendering contracts.
- `visual_stage_driver` — Audio spectrum and visual effect drivers.
- `visual_stage_hub` — Visual stage hub.
- `visual_stage_connector` — Dependency injection and service initialization glue.
- `visual_stage_ui` — Visual stage canvas and visualizer UI.

## Dependency Rules

`visual_stage_ui` / `visual_stage_connector` -> `visual_stage_hub` / `visual_stage_driver` -> `visual_stage_protocol` (one-way only; drivers must never depend on hub).
