# tag_editor

ID3 tag and metadata editor micro-package cluster for Musicoly, following the 5-layer Protocol-Hub-Driver-Connector-UI architecture.

## Structure

- `tag_editor_protocol` — Audio metadata and tag editing contracts.
- `tag_editor_driver` — Local audio file tag reading and writing drivers.
- `tag_editor_hub` — Tag editing hub.
- `tag_editor_connector` — Dependency injection and service initialization glue.
- `tag_editor_ui` — ID3 tag editor dialog and batch editing UI.

## Dependency Rules

`tag_editor_ui` / `tag_editor_connector` -> `tag_editor_hub` / `tag_editor_driver` -> `tag_editor_protocol` (one-way only; drivers must never depend on hub).
