#!/usr/bin/env bash
# Starts the Tattva Forensics backend with a persistent data directory.
#
# All users, password hashes and sessions live in
#   $TATTVA_DATA_DIR/investigations.sqlite3
# Keep TATTVA_DATA_DIR out of OS temp directories: the OS wipes temp dirs,
# and a wiped DB silently re-created on startup makes every login return
# 401 "Invalid username or password".
set -euo pipefail

cd "$(dirname "$0")"

export TATTVA_ENV="${TATTVA_ENV:-development}"
export TATTVA_DATA_DIR="${TATTVA_DATA_DIR:-$PWD/backend/data}"
export TATTVA_CORS_ORIGINS="${TATTVA_CORS_ORIGINS:-http://localhost:5173,http://127.0.0.1:5173}"

echo "Tattva data directory: $TATTVA_DATA_DIR"

if [ "$TATTVA_ENV" = "production" ]; then
  # Render (and most hosts) route traffic to the port they inject via $PORT;
  # the server must bind 0.0.0.0 to be reachable, and --reload is dev-only.
  exec python -m uvicorn backend.api.main:app \
    --host 0.0.0.0 --port "${PORT:-8000}"
fi

exec python -m uvicorn backend.api.main:app --reload
