#!/bin/bash
# ============================================================
# Lucide React Icon Browser — start script
# ============================================================
# Starts a local static server for viewer/index.html on port 5173.
# Uses `npx serve` so no node_modules are created in this directory.
# ============================================================

set -e

PORT=5173
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VIEWER_DIR="$(cd "$SCRIPT_DIR/../viewer" && pwd)"
PID_FILE="/tmp/lucide-skill.pid"
URL="http://localhost:$PORT"

find_command() {
  local name="$1"
  shift

  if command -v "$name" >/dev/null 2>&1; then
    command -v "$name"
    return 0
  fi

  for candidate in "$@"; do
    if [ -x "$candidate" ]; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done

  return 1
}

NODE_CMD="$(find_command node \
  "/mnt/c/Program Files/nodejs/node.exe" \
  "/c/Program Files/nodejs/node.exe")" || true

NPX_CMD="$(find_command npx \
  "/mnt/c/Program Files/nodejs/npx" \
  "/mnt/c/Program Files/nodejs/npx.cmd" \
  "/c/Program Files/nodejs/npx" \
  "/c/Program Files/nodejs/npx.cmd")" || true

uses_windows_node() {
  case "$1" in
    *.exe|*.cmd|/mnt/*|/c/*) return 0 ;;
    *) return 1 ;;
  esac
}

convert_for_windows_node() {
  local value="$1"
  if command -v wslpath >/dev/null 2>&1; then
    wslpath -w "$value"
  else
    printf '%s\n' "$value"
  fi
}

# ---------- Pre-checks ----------
if [ -z "$NODE_CMD" ]; then
  echo "❌ Node.js is required but not found. Install from https://nodejs.org/"
  exit 1
fi

if [ -z "$NPX_CMD" ]; then
  echo "❌ npx is required but not found. Update Node.js to >= 14."
  exit 1
fi

# ---------- Scan current project ----------
PROJECT_ROOT="$(pwd)"
SCAN_SCRIPT="$SCRIPT_DIR/scan-project.mjs"
SCAN_PROJECT_ROOT="$PROJECT_ROOT"
SERVE_VIEWER_DIR="$VIEWER_DIR"
if uses_windows_node "$NODE_CMD"; then
  SCAN_SCRIPT="$(convert_for_windows_node "$SCAN_SCRIPT")"
  SCAN_PROJECT_ROOT="$(convert_for_windows_node "$SCAN_PROJECT_ROOT")"
fi
if uses_windows_node "$NPX_CMD"; then
  SERVE_VIEWER_DIR="$(convert_for_windows_node "$SERVE_VIEWER_DIR")"
fi
echo "🔍 Scanning project for lucide-react icons..."
if "$NODE_CMD" "$SCAN_SCRIPT" "$SCAN_PROJECT_ROOT"; then
  echo "✓ Scan complete"
else
  echo "⚠️  Scan failed, continuing without project icon data"
fi

# ---------- Check if already running ----------
if [ -f "$PID_FILE" ]; then
  OLD_PID=$(cat "$PID_FILE")
  if kill -0 "$OLD_PID" 2>/dev/null; then
    echo "✓ Icon browser is already running at $URL (PID $OLD_PID)"
    # Try to focus existing browser tab by opening URL again
    if command -v open >/dev/null 2>&1; then
      open "$URL" 2>/dev/null || true
    elif command -v xdg-open >/dev/null 2>&1; then
      xdg-open "$URL" 2>/dev/null || true
    elif command -v start >/dev/null 2>&1; then
      start "$URL" 2>/dev/null || true
    fi
    exit 0
  else
    rm -f "$PID_FILE"
  fi
fi

# ---------- Check port availability ----------
if command -v lsof >/dev/null 2>&1; then
  if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1; then
    echo "⚠️  Port $PORT is in use by another process."
    echo "    Edit PORT in scripts/start.sh to use a different port,"
    echo "    or stop the process using port $PORT."
    exit 1
  fi
fi

if ! "$NODE_CMD" -e 'const net = require("node:net"); const port = Number(process.argv[1]); const hosts = ["127.0.0.1", "::1"]; let index = 0; function checkNext() { if (index >= hosts.length) process.exit(0); const server = net.createServer(); server.once("error", () => process.exit(1)); server.once("listening", () => server.close(() => { index += 1; checkNext(); })); server.listen(port, hosts[index]); } checkNext();' "$PORT"; then
  echo "鈿狅笍  Port $PORT is in use by another process."
  echo "    Edit PORT in scripts/start.sh to use a different port,"
  echo "    or stop the process using port $PORT."
  exit 1
fi

if curl -sf "$URL" -o /dev/null 2>/dev/null; then
  echo "鈿狅笍  Port $PORT is in use by another process."
  echo "    Edit PORT in scripts/start.sh to use a different port,"
  echo "    or stop the process using port $PORT."
  exit 1
fi

# ---------- Start server ----------
echo "🚀 Starting Lucide icon browser..."
echo "📂 Serving: $VIEWER_DIR"
echo "🔌 Port: $PORT"

# Start serve in background, suppress its noisy default output
nohup "$NPX_CMD" --yes serve "$SERVE_VIEWER_DIR" -l $PORT --no-clipboard --single >/tmp/lucide-skill.log 2>&1 &
SERVER_PID=$!
echo $SERVER_PID > "$PID_FILE"

# ---------- Wait for ready ----------
echo "⏳ Waiting for server to start..."
MAX_TRIES=30
for i in $(seq 1 $MAX_TRIES); do
  if curl -sf "$URL" -o /dev/null 2>/dev/null; then
    echo "✅ Ready: $URL"
    break
  fi
  if [ $i -eq $MAX_TRIES ]; then
    echo "❌ Server didn't respond in time. Check /tmp/lucide-skill.log for errors."
    exit 1
  fi
  sleep 0.3
done

# ---------- Open browser ----------
if command -v open >/dev/null 2>&1; then
  # macOS
  open "$URL" 2>/dev/null || true
elif command -v xdg-open >/dev/null 2>&1; then
  # Linux
  xdg-open "$URL" 2>/dev/null || true
elif command -v start >/dev/null 2>&1; then
  # Windows (Git Bash)
  start "$URL" 2>/dev/null || true
else
  echo "💡 Open this URL manually: $URL"
fi

echo ""
echo "📌 To stop the server: bash scripts/stop.sh"
echo "📋 Server PID: $SERVER_PID (saved to $PID_FILE)"
