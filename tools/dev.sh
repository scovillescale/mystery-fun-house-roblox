#!/usr/bin/env bash
# Mystery Fun House — install packages, build place, open Studio, start Rojo sync.
# Author: Weavervilles / Emmett Quinn Scoville

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

export PATH="${HOME}/.rokit/bin:${PATH}"

PLACE_FILE="Mystery Fun House.rbxlx"
PLACE_PATH="${ROOT}/${PLACE_FILE}"
ROJO_PORT="${ROJO_PORT:-34872}"
STUDIO_BIN="/Applications/RobloxStudio.app/Contents/MacOS/RobloxStudio"
STUDIO_LOG="${ROOT}/logs/studio.log"

require_command() {
	local name="$1"
	local hint="$2"
	if ! command -v "$name" >/dev/null 2>&1; then
		echo "error: '$name' not found on PATH." >&2
		echo "$hint" >&2
		exit 1
	fi
}

require_command wally "Install tools with: rokit install (wally is listed in rokit.toml)"
require_command rojo "Install Rojo with: brew install rojo  OR  rokit add rojo-rbx/rojo && rokit install"

if [[ "$(uname -s)" != "Darwin" ]]; then
	echo "error: opening Roblox Studio is only supported on macOS in this script." >&2
	exit 1
fi

echo "==> Installing Wally packages..."
wally install

echo "==> Building place file: ${PLACE_FILE}"
rojo build -o "$PLACE_FILE"

if [[ ! -f "$PLACE_PATH" ]]; then
	echo "error: place file was not created at ${PLACE_PATH}" >&2
	exit 1
fi

if [[ ! -x "$STUDIO_BIN" ]]; then
	echo "error: Roblox Studio not found at ${STUDIO_BIN}" >&2
	exit 1
fi

mkdir -p "${ROOT}/logs"

echo "==> Opening place in Roblox Studio..."
echo "    Studio logs: ${STUDIO_LOG}"
# macOS `open -a` often launches Studio without passing the file. Use Studio's CLI instead.
{
	echo ""
	echo "=== Studio session $(date '+%Y-%m-%d %H:%M:%S') ==="
	echo "Place: ${PLACE_PATH}"
} >>"$STUDIO_LOG"
"$STUDIO_BIN" -task EditFile -localPlaceFile "$PLACE_PATH" >>"$STUDIO_LOG" 2>&1 &

echo ""
echo "==> Starting Rojo live sync on port ${ROJO_PORT}..."
echo "    In Studio: Plugins → Rojo → Connect (localhost:${ROJO_PORT})"
echo "    Press Ctrl+C to stop."
echo ""

rojo serve --port "$ROJO_PORT"
