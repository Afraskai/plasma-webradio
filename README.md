# Webradio Plasmoid

Ein kleines Plasmoid für **KDE Plasma 6**, das Webradio-Streams direkt auf dem
Desktop oder im Panel abspielt. Es nutzt ausschließlich Qt6-Bordmittel
(`MediaPlayer` / `AudioOutput` aus QtMultimedia) — kein externer Player, kein
Hintergrundprozess, keine Abhängigkeit von einem bestimmten Rechner oder Nutzer.

## Funktionen

- Sender als farbige Balken: **Klick auf einen Balken = Play/Stop**
- Sender beliebig hinzufügen, entfernen und umfärben (Einstellungsdialog)
- Mitgelieferte Presets einzeln ab-/anschaltbar, inklusive „Alle Presets
  wiederherstellen“
- Lautstärke-Regler direkt im Widget (gilt nur für dieses Widget)
- Stummschaltung
- Dezent animierte Wiedergabe: sanft atmender Equalizer und grün leuchtendes Notensymbol
  und langsam scrollender Songtitel (falls der Stream Metadaten liefert)
- Widget-Höhe passt sich der Anzahl der Sender an
- Kompakte Panel-Ansicht: Klick = Play/Stop, Mausrad = Sender wechseln
- Kein Autoplay nach dem Anmelden

## Voraussetzungen

- KDE Plasma 6
- Qt 6 Multimedia **inklusive QML-Modul** muss installiert sein. Beispiele:
  - Arch Linux: `qt6-multimedia`, `qt6-multimedia-ffmpeg`
  - Debian / Ubuntu: `qml6-module-qtmultimedia` (plus Multimedia-Backend)
- Für die Kommandozeilen-Installation: `kpackagetool6` (aus `kpackage-tools`)
- Für `package.sh`: `python3`

## Installation

### Weg 1: GUI

```bash
./package.sh
```

Danach:

1. Rechtsklick auf den Desktop → **Bearbeitungsmodus**
2. **Miniprogramme hinzufügen …**
3. **Neue Widgets herunterladen** → **„Installieren aus lokaler Datei …"**
4. Die erzeugte Datei `webradio-v0.1.0.plasmoid` auswählen

Das Widget erscheint danach unter **Webradio**.

### Weg 2: Konsole

```bash
./install.sh
```

Installiert oder aktualisiert das Paket für den aktuellen Benutzer und startet
`plasmashell` neu.

## Konfiguration

**Zahnrad oben rechts im Widget** (alternativ: Rechtsklick → **Widget-Eigenschaften**
→ **Allgemein**):

| Einstellung | Bedeutung |
|---|---|
| Senderliste | Ein Sender pro Zeile: `Name | URL | #RRGGBB` |
| Haken in der Zeile | Vorgabe-Sender einzeln an-/ausschalten (sitzt direkt in der Liste) |
| `+ Sender hinzufügen` / `−` | Zeilen hinzufügen oder entfernen |
| `Alle Presets wiederherstellen` | Alle Vorgaben wieder einschalten |
| Animation bei Wiedergabe | Equalizer, Animation des Notensymbols und Lauftext abschalten |

**Tipp — Sender finden:** Die Stream-URL steht meist auf der Website des Senders:
Rechtsklick auf den eingebetteten Player → *Linkadresse kopieren*. Eine große,
durchsuchbare Liste gibt es auf [radio-browser.info](https://www.radio-browser.info/)
(dort bei einem Sender auf *Copy Stream URL*). Manche Sender liefern mehrere
Formate (MP3/AAC) — einfach ausprobieren, welche in Plasma laufen.

Vorbelegte Sender (öffentliche Streams, stehen auch in `presets.js`):

```
SWR1 BW|https://liveradio.swr.de/sw282p3/swr1bw/play.mp3|#f59e0b
SWR3|https://liveradio.swr.de/sw282p3/swr3/play.mp3|#ef4444
SWR4 BW|https://liveradio.swr.de/sw282p3/swr4bw/play.mp3|#22c55e
SWR Kultur|https://liveradio.swr.de/sw282p3/swr2/play.mp3|#a78bfa
Radio Seefunk|https://webradio.radio-seefunk.de/live|#00d4ff
```

Weitere Sender lassen sich durch Einfügen einer analogen Zeile ergänzen. Stream-
URLs ändern sich gelegentlich — dann einfach hier anpassen. Ein abgehaktes
Preset bleibt als ausgegraute Zeile stehen (damit man es einzeln wieder
anhaken kann), erscheint aber nicht mehr im Widget. Eigene Sender werden davon
nicht angefasst.

## Bedienung

- **Desktop-Ansicht:** Senderbalken anklicken → Play/Stop. Unten Lautstärke
  (Regler ziehen, anklicken oder Mausrad) und Mute. Das **Zahnrad** oben rechts
  öffnet direkt die Senderverwaltung.
- **Panel-Ansicht:** Klick → Play/Stop, Mausrad → nächster/vorheriger Sender.
- **Tooltip:** aktueller Sender, Status und Lautstärke.
- Die Lautstärke des Betriebssystems bleibt unverändert; der Widget-Regler wirkt
  zusätzlich und nur auf die Wiedergabe dieses Widgets.

## Hinweise

- Die Widget-Höhe folgt der Senderanzahl (breiter wird das Widget dabei nicht):
  Sender hinzufügen lässt es wachsen, entfernen schrumpft es wieder.
- Webradio-Streams sind Live-Streams: Es gibt keine Zeitleiste und kein Spulen.
- Das Widget liest Titel aus Qt Multimedia und zusätzlich aus ICY-Metadaten des
  laufenden HTTP(S)-Streams. Die ICY-Abfrage öffnet alle 30 Sekunden kurz eine
  separate Verbindung zum selben Sender. Fehlt ein Titel, steht dort der Hostname.
- Wenn `import QtMultimedia` nicht gefunden wird, ist das QML-Modul von Qt
  Multimedia nicht installiert (siehe Voraussetzungen).

## Struktur

```
package/
├── metadata.json
└── contents/
    ├── config/
    │   ├── main.xml
    │   ├── config.qml
    │   └── config/ConfigGeneral.qml
    └── ui/
        ├── main.qml
        ├── presets.js
        ├── stationStorage.js
        ├── IcyMetadata.qml
        ├── FullRepresentation.qml
        ├── CompactRepresentation.qml
        ├── StationBar.qml
        ├── Equalizer.qml
        └── SongTicker.qml
```

## Lizenz

GPL-2.0-or-later — siehe [LICENSE](LICENSE).

Autor: Florre
