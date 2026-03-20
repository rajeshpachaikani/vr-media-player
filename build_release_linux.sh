#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
EXPORT_PRESETS_FILE="$ROOT_DIR/export_presets.cfg"
OUT_DIR="${OUT_DIR:-$ROOT_DIR/dist/linux}"
X86_PRESET="${X86_PRESET:-Linux/X11}"
ARM64_PRESET="${ARM64_PRESET:-Linux ARM64}"
APP_NAME="${APP_NAME:-vr-media-player}"
GODOT_BIN="${GODOT_BIN:-}"
BUILD_ARM64=false

usage() {
  cat <<EOF
Usage: $(basename "$0") [--arm64]

Builds a release export for Linux x86_64 as a single executable (embedded PCK).

Environment overrides:
  GODOT_BIN      Path to Godot binary (auto-detected if not set)
  OUT_DIR        Output directory (default: dist/linux)
  APP_NAME       Output filename base (default: vr-media-player)
  X86_PRESET     x86_64 export preset name (default: Linux/X11)
  ARM64_PRESET   arm64 export preset name (default: Linux ARM64)
EOF
}

for arg in "$@"; do
  case "$arg" in
    --arm64) BUILD_ARM64=true ;;
    -h|--help) usage; exit 0 ;;
    *)
      echo "Unknown argument: $arg" >&2
      usage
      exit 1
      ;;
  esac
done

if [[ ! -f "$EXPORT_PRESETS_FILE" ]]; then
  echo "Missing export presets file: $EXPORT_PRESETS_FILE" >&2
  exit 1
fi

if [[ -z "$GODOT_BIN" ]]; then
  if command -v godot >/dev/null 2>&1; then
    GODOT_BIN="godot"
  elif command -v godot4 >/dev/null 2>&1; then
    GODOT_BIN="godot4"
  else
    echo "Godot binary not found. Install Godot 4.3+ and set GODOT_BIN." >&2
    exit 1
  fi
fi

mkdir -p "$OUT_DIR"

echo "Building Linux x86_64 release..."
"$GODOT_BIN" --headless --path "$ROOT_DIR" --export-release "$X86_PRESET" "$OUT_DIR/$APP_NAME-x86_64"
chmod +x "$OUT_DIR/$APP_NAME-x86_64" || true
echo "Created: $OUT_DIR/$APP_NAME-x86_64"

if $BUILD_ARM64; then
  if grep -q "name=\"$ARM64_PRESET\"" "$EXPORT_PRESETS_FILE"; then
    echo "Building Linux arm64 release..."
    "$GODOT_BIN" --headless --path "$ROOT_DIR" --export-release "$ARM64_PRESET" "$OUT_DIR/$APP_NAME-arm64"
    chmod +x "$OUT_DIR/$APP_NAME-arm64" || true
    echo "Created: $OUT_DIR/$APP_NAME-arm64"
  else
    echo "Skipped arm64: preset \"$ARM64_PRESET\" not found in export_presets.cfg" >&2
  fi
fi

echo "Done."
