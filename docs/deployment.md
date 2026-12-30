# Deployment Guide (Milestone 1)

## Principles
- Mount user music libraries **read-only** (`:ro`).
- Bind `enfilade-server` to `127.0.0.1:8080` and terminate TLS with a reverse proxy (Caddy/Nginx) for remote access.
- Back up `/data/enfilade.db` using SQLite's online backup command (see `scripts/backup.sh`). `/cache` is disposable.
