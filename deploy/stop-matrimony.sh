#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PID_FILE="${SCRIPT_DIR}/inai-matrimony-backend.pid"

if [ ! -f "$PID_FILE" ]; then
    echo "[INFO] No PID file found (${PID_FILE}). Service may not be running."
    exit 0
fi

PID="$(cat "$PID_FILE" 2>/dev/null || true)"
if [ -n "$PID" ] && kill -0 "$PID" 2>/dev/null; then
    echo "[INFO] Stopping inai-matrimony-backend (PID: ${PID})..."
    kill "$PID"
    for _ in $(seq 1 15); do
        if ! kill -0 "$PID" 2>/dev/null; then
            break
        fi
        sleep 1
    done
    if kill -0 "$PID" 2>/dev/null; then
        kill -9 "$PID" || true
    fi
    echo "[OK] Service stopped."
else
    echo "[INFO] Process ${PID} is not running."
fi
rm -f "$PID_FILE"
