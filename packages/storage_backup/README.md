# storage_backup

Storage and backup micro-package cluster for Musicoly, following the 5-layer Protocol-Hub-Driver-Connector-UI architecture.

## Structure

- `storage_backup_protocol` — Storage and backup contracts.
- `storage_backup_driver` — Local JSON backup and WebDAV private cloud sync drivers.
- `storage_backup_hub` — Backup and restore hub.
- `storage_backup_connector` — Dependency injection and service initialization glue.
- `storage_backup_ui` — Cache management and backup/restore UI.

## Dependency Rules

`storage_backup_ui` / `storage_backup_connector` -> `storage_backup_hub` / `storage_backup_driver` -> `storage_backup_protocol` (one-way only; drivers must never depend on hub).
