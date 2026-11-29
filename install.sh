#!/bin/bash
# krnr Dock – Installation/Aktualisierung (macOS 14+, Apple Silicon und Intel).
#   curl -fsSL https://raw.githubusercontent.com/akrnr/krnr-dock/main/install.sh | bash
# Lädt die aktuelle Version per curl, prüft SHA-256 und Code-Signatur und
# installiert nach /Applications. Danach aktualisiert sich die App selbst (Sparkle).
set -euo pipefail
REPO="akrnr/krnr-dock"
RAW="https://raw.githubusercontent.com/$REPO/main"
APP="krnr Dock.app"
DEST="/Applications/$APP"

[ "$(uname -s)" = Darwin ] || { echo "Nur für macOS." >&2; exit 1; }

version="$(curl -fsSL "$RAW/latest")"
sum="$(curl -fsSL "$RAW/latest.sha256")"
url="https://github.com/$REPO/releases/download/v$version/krnr-Dock-$version.zip"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

echo "Lade krnr Dock $version …"
curl -fL --progress-bar -o "$tmp/krnr-Dock.zip" "$url"
echo "$sum  $tmp/krnr-Dock.zip" | shasum -a 256 -c - >/dev/null || { echo "Prüfsumme stimmt nicht – Abbruch." >&2; exit 1; }
ditto -x -k "$tmp/krnr-Dock.zip" "$tmp/app"
codesign --verify --deep --strict "$tmp/app/$APP" || { echo "Signatur ungültig – Abbruch." >&2; exit 1; }

if pgrep -xq KrnrDock; then
    echo "Beende laufendes krnr Dock …"
    osascript -e 'quit app id "at.akrnr.dock"' 2>/dev/null || pkill -x KrnrDock || true
    sleep 2
fi
rm -rf "$DEST"
ditto "$tmp/app/$APP" "$DEST"
open "$DEST"
echo "Installiert: $DEST ($version). Updates kommen ab jetzt automatisch."
