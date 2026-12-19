# theme_aesthetic

Theme and aesthetic styling micro-package cluster for Musicoly, following the 5-layer Protocol-Hub-Driver-Connector-UI architecture.

## Structure

- `theme_aesthetic_protocol` — Theme tokens, color schemes, and aesthetic contracts.
- `theme_aesthetic_driver` — Theme preset and dynamic color extraction drivers.
- `theme_aesthetic_hub` — Theme management hub.
- `theme_aesthetic_connector` — Dependency injection and service initialization glue.
- `theme_aesthetic_ui` — Theme picker and aesthetic customization UI.

## Dependency Rules

`theme_aesthetic_ui` / `theme_aesthetic_connector` -> `theme_aesthetic_hub` / `theme_aesthetic_driver` -> `theme_aesthetic_protocol` (one-way only; drivers must never depend on hub).
