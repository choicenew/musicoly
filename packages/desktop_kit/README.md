# desktop_kit

Desktop integration micro-package cluster for Musicoly, following the 5-layer Protocol-Hub-Driver-Connector-UI architecture.

## Structure

- `desktop_kit_protocol` — Desktop window, tray, and system integration contracts.
- `desktop_kit_driver` — Platform-specific desktop drivers.
- `desktop_kit_hub` — Desktop integration hub.
- `desktop_kit_connector` — Dependency injection and service initialization glue.
- `desktop_kit_ui` — Desktop-specific UI controls and window chrome.

## Dependency Rules

`desktop_kit_ui` / `desktop_kit_connector` -> `desktop_kit_hub` / `desktop_kit_driver` -> `desktop_kit_protocol` (one-way only; drivers must never depend on hub).
