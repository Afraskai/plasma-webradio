#!/usr/bin/env bash
set -euo pipefail

# Erzeugt eine .plasmoid-Datei fuer die GUI-Installation:
#   Bearbeitungsmodus -> Miniprogramme hinzufuegen -> Neue Widgets herunterladen
#   -> "Installieren aus lokaler Datei" -> plasma-webradio-v0.2.0.plasmoid waehlen
#
# Wichtig: Eine .plasmoid-Datei ist ein ZIP-Archiv (KDE-Mime "application/x-plasma"
# ist <sub-class-of application/zip>). tar/tar.gz wird von KPackage NICHT akzeptiert.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

VERSION="0.2.0"
NAME_OUT="plasma-webradio-v${VERSION}.plasmoid"

if [ ! -f "package/metadata.json" ]; then
    echo "Fehler: package/metadata.json nicht gefunden" >&2
    exit 1
fi

source "$SCRIPT_DIR/package-common.sh"
stage_package "$SCRIPT_DIR"

# Das Archiv enthaelt metadata.json + contents/ an der Wurzel (KPackage-Konvention)
# ZIP erzeugen mit python3 (kein zip-Binary vorausgesetzt)
python3 - "$NAME_OUT" "$STAGED_PACKAGE_DIR" <<'PY'
import os
import sys
import zipfile

out, pkg_dir = sys.argv[1:]

files = []
for root, _dirs, names in os.walk(pkg_dir):
    for name in names:
        rel = os.path.relpath(os.path.join(root, name), pkg_dir)
        files.append((os.path.join(root, name), rel))

with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for abspath, relpath in sorted(files):
        z.write(abspath, relpath)

print("ZIP-Eintraege: %d" % len(files))
PY

echo ">> Erstellt: $NAME_OUT (ZIP)"
echo ">> GUI-Installation: Rechtsklick Desktop -> Bearbeitungsmodus ->"
echo "                      Miniprogramme hinzufuegen -> Neue Widgets herunterladen"
echo "                      -> 'Installieren aus lokaler Datei' -> Datei waehlen"
