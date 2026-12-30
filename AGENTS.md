# AGENTS.md — enfilade-deploy

Deployment manifests, reverse-proxy examples, and operational scripts for self-hosting **enfilade**.

## Rules
- Always mount user music directories **read-only** (`:ro`).
- Bind `enfilade-server` to `127.0.0.1:8080` by default; assume TLS terminates at a reverse proxy for remote access.
- `/cache` is disposable; `/data/enfilade.db` is the source of truth and must be backed up with SQLite's online backup command (`scripts/backup.sh`).
- Never commit real credentials, tokens, `.env` files, or personal host paths.
- Keep scripts POSIX/bash-safe (`set -euo pipefail`) and executable (`chmod +x`).

## Commits
Use Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`).
