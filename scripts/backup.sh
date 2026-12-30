#!/usr/bin/env bash
set -euo pipefail

# Consistent online backup of the enfilade SQLite database.
DB_PATH="${1:-/data/enfilade.db}"
BACKUP_DIR="${2:-./backups}"
TIMESTAMP="$(date -u +%Y%m%dT%H%M%SZ)"
OUT="${BACKUP_DIR}/enfilade-${TIMESTAMP}.db"

mkdir -p "${BACKUP_DIR}"
sqlite3 "${DB_PATH}" ".backup '${OUT}'"
echo "Backup written to ${OUT}"
