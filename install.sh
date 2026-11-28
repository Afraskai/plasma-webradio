#!/usr/bin/env bash
set -euo pipefail

# Installiert (oder aktualisiert) Plasma WebRadio für den aktuellen Benutzer
# und startet plasmashell neu, damit das Widget in der Liste erscheint.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ID="org.webradio.plasmoid"

if [ ! -f "$SCRIPT_DIR/package/metadata.json" ]; then
    echo "Fehler: Paket nicht gefunden unter $SCRIPT_DIR/package" >&2
    exit 1
fi

if ! command -v kpackagetool6 >/dev/null 2>&1; then
    echo "Fehler: kpackagetool6 nicht gefunden (kpackage-tools installieren)" >&2
    exit 1
fi

source "$SCRIPT_DIR/package-common.sh"
stage_package "$SCRIPT_DIR"

echo ">> Installiere/Aktualisiere $ID ..."
if kpackagetool6 --type Plasma/Applet --install "$STAGED_PACKAGE_DIR" 2>/dev/null; then
    echo ">> Neu installiert."
else
    kpackagetool6 --type Plasma/Applet --upgrade "$STAGED_PACKAGE_DIR"
    echo ">> Aktualisiert."
fi

echo ">> plasmashell wird neu gestartet ..."
kquitapp6 plasmashell 2>/dev/null || true
sleep 1
nohup plasmashell >/dev/null 2>&1 &
disown

echo ">> Fertig. Widget im Bearbeitungsmodus unter 'Miniprogramme hinzufügen' suchen ('Plasma WebRadio')."
