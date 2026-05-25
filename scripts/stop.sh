#!/bin/bash
# ============================================================
# Lucide React Icon Browser — stop script
# ============================================================

PID_FILE="/tmp/lucide-skill.pid"

if [ ! -f "$PID_FILE" ]; then
  echo "ℹ️  No running server found (no PID file)."
  exit 0
fi

PID=$(cat "$PID_FILE")

if kill -0 "$PID" 2>/dev/null; then
  kill "$PID" 2>/dev/null && echo "✅ Stopped icon browser (PID $PID)"

  # Give it a moment to shut down cleanly
  sleep 0.5

  # Force kill if still alive
  if kill -0 "$PID" 2>/dev/null; then
    kill -9 "$PID" 2>/dev/null && echo "✅ Force-killed (PID $PID)"
  fi
else
  echo "ℹ️  Process $PID is not running."
fi

rm -f "$PID_FILE"
rm -f /tmp/lucide-skill.log
