#!/usr/bin/env bash
set -euo pipefail

# Installiert (oder aktualisiert) das Webradio-Plasmoid für den aktuellen Benutzer
# und startet plasmashell neu, damit das Widget in der Liste erscheint.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_DIR="$SCRIPT_DIR/package"
ID="org.webradio.plasmoid"

if [ ! -f "$PACKAGE_DIR/metadata.json" ]; then
    echo "Fehler: Paket nicht gefunden unter $PACKAGE_DIR" >&2
    exit 1
fi

if ! command -v kpackagetool6 >/dev/null 2>&1; then
    echo "Fehler: kpackagetool6 nicht gefunden (kpackage-tools installieren)" >&2
    exit 1
fi

echo ">> Installiere/Aktualisiere $ID ..."
if kpackagetool6 --type Plasma/Applet --install "$PACKAGE_DIR" 2>/dev/null; then
    echo ">> Neu installiert."
else
    kpackagetool6 --type Plasma/Applet --upgrade "$PACKAGE_DIR"
    echo ">> Aktualisiert."
fi

echo ">> plasmashell wird neu gestartet ..."
kquitapp6 plasmashell 2>/dev/null || true
sleep 1
nohup plasmashell >/dev/null 2>&1 &
disown

echo ">> Fertig. Widget im Bearbeitungsmodus unter 'Miniprogramme hinzufügen' suchen ('Webradio')."
