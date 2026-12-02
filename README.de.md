# Plasma WebRadio

[English](README.md) | **Deutsch**

Ein kleines Plasmoid für **KDE Plasma 6**, das Webradio-Streams direkt auf dem
Desktop oder im Panel abspielt. Es nutzt ausschließlich Qt6-Bordmittel
(`MediaPlayer` / `AudioOutput` aus QtMultimedia) — kein externer Player, kein
Hintergrundprozess, keine Abhängigkeit von einem bestimmten Rechner oder Nutzer.

Erhältlich im [KDE Store](https://store.kde.org/p/2383003/).

## Screenshots

### Hauptansicht

![Plasma WebRadio mit Senderliste und Lautstärkeregler](images/webradio_main_glass.png)

### Einstellungen

![Einstellungsdialog zur Verwaltung der Radiosender](images/webradio_settings.png)

### Sendersuche

![Suchdialog zum Finden von Radiosendern](images/webradio_search.png)

## Funktionen

- Sender als farbige Balken: **Klick auf einen Balken = Play/Stop**
- Sender beliebig hinzufügen, entfernen und umfärben (Einstellungsdialog)
- Sender in den Einstellungen manuell oder alphabetisch sortieren
- Sender einzeln aktivieren oder deaktivieren; keine voreingestellten Sender
- Lautstärke-Regler direkt im Widget (gilt nur für dieses Widget)
- Ausgabegerät im Widget wählbar (Klick auf das Lautsprechersymbol), inklusive
  Stummschaltung; Auswahl bleibt nach einem Neustart erhalten
- Dezent animierte Wiedergabe: sanft atmender Equalizer, ein Notensymbol mit
  dezentem Leuchten in der Plasma-Akzentfarbe (im Klassisch-Modus grün) und
  langsam scrollender Songtitel (falls der Stream Metadaten liefert)
- Widget-Höhe passt sich der Anzahl der Sender an
- Kompakte Panel-Ansicht: Klick = Play/Stop, Mausrad = Sender wechseln
- Umschaltbares Design: **Glas** (Standard) nutzt Plasma-Farben und native
  Hintergrundeffekte; **Klassisch** stellt das bisherige dunkle Aussehen wieder her
- Deutsche und englische Oberfläche, passend zur bevorzugten Sprache von Plasma
- Kein Autoplay nach dem Anmelden

## Voraussetzungen

- KDE Plasma 6
- Qt 6 Multimedia **inklusive QML-Modul** muss installiert sein. Beispiele:
  - Arch Linux: `qt6-multimedia`, `qt6-multimedia-ffmpeg`
  - Debian / Ubuntu: `qml6-module-qtmultimedia` (plus Multimedia-Backend)
- Für die Kommandozeilen-Installation: `kpackagetool6` (aus `kpackage-tools`)
- Für `package.sh` und `install.sh`: `msgfmt` (aus `gettext`)
- Für `package.sh`: `python3`

## Installation

### Weg 1: KDE Store (empfohlen)

Installiere das Widget direkt aus dem
[KDE Store](https://store.kde.org/p/2383003/) oder wähle per Rechtsklick auf den
Desktop **Bearbeitungsmodus → Miniprogramme hinzufügen … → Neue Widgets
herunterladen → Plasma-Miniprogramme herunterladen** und suche nach
**Plasma WebRadio**.

### Weg 2: GUI (lokale Datei)

Lade das aktuelle `.plasmoid`-Paket unter
[GitHub Releases](https://github.com/Afraskai/plasma-webradio/releases/latest)
herunter.

Danach:

1. Rechtsklick auf den Desktop → **Bearbeitungsmodus**
2. **Miniprogramme hinzufügen …**
3. **Neue Widgets herunterladen** → **„Installieren aus lokaler Datei …"**
4. Die heruntergeladene `.plasmoid`-Datei auswählen

Das Widget erscheint danach unter **Plasma WebRadio**.

### Weg 3: Konsole (aus dem Quellcode)

```bash
./install.sh
```

Installiert oder aktualisiert das Paket für den aktuellen Benutzer und startet
`plasmashell` neu.

### Paket selbst erstellen

Wenn du den Quellcode heruntergeladen hast, erstellst du das `.plasmoid`-Paket
mit:

```bash
./package.sh
```

Das Paket wird im Projektverzeichnis abgelegt.

## Konfiguration

**Zahnrad oben rechts im Widget** (alternativ: Rechtsklick → **Widget-Eigenschaften**
→ **Allgemein**):

| Einstellung | Bedeutung |
|---|---|
| Senderliste | Ein Sender pro Zeile: `Name \| URL \| #RRGGBB` |
| Haken in der Zeile | Jeden Sender einzeln für das Widget aktivieren oder deaktivieren |
| `Sender suchen …` | Nach Sendernamen suchen und Treffer aus Radio Browser übernehmen |
| `+ Sender hinzufügen` / `−` | Zeilen hinzufügen oder entfernen |
| `↑` / `↓` | Einen Sender in der Liste nach oben oder unten verschieben |
| `A–Z sortieren` | Sender nach Namen sortieren |
| Design | **Glas** (Standard) folgt dem Plasma-Stil; **Klassisch** stellt das bisherige dunkle Design wieder her |
| Glas-Transparenz | Stellt die inneren Glasflächen von 0 bis 100 % ein; höhere Werte lassen den Hintergrund stärker durchscheinen |
| Animation bei Wiedergabe | Equalizer, Animation des Notensymbols und Lauftext abschalten |

Die Reihenfolge erscheint nach **Anwenden** oder **OK** auch im Widget.
Beim Glas-Design hängen Hintergrundunschärfe, Transparenz und der äußere Rahmen
vom Plasma-Stil und den Systemeinstellungen ab. Die kompakte Panel-Ansicht nutzt
eine semitransparente Fläche über dem Panel-Hintergrund.

**Sendersuche:** Erst bei Klick auf **Suchen** oder per Enter wird der Suchbegriff
an die [kostenlose Radio-Browser-API](https://api.radio-browser.info/) gesendet.
**Übernehmen** ergänzt Name und Stream-URL in der Liste; gespeichert wird mit
**Anwenden** oder **OK**. Es ist kein Konto nötig.

**Manuell hinzufügen:** Die Stream-URL steht meist auf der Website des Senders:
Rechtsklick auf den eingebetteten Player → *Linkadresse kopieren*. Eine große,
durchsuchbare Liste gibt es auf [radio-browser.info](https://www.radio-browser.info/)
(dort bei einem Sender auf *Copy Stream URL*). Manche Sender liefern mehrere
Formate (MP3/AAC) — einfach ausprobieren, welche in Plasma laufen.

Neue Widgets starten mit einer leeren Senderliste. Bereits gespeicherte Sender
bleiben bei einem Update erhalten. Ein deaktivierter Sender bleibt als
ausgegraute Zeile in den Einstellungen und erscheint nicht mehr im Widget.

## Bedienung

- **Desktop-Ansicht:** Senderbalken anklicken → Play/Stop. Unten Lautstärke
  (Regler ziehen, anklicken oder Mausrad). Das **Lautsprechersymbol** öffnet die
  Liste der Ausgabegeräte (z. B. Bluetooth-Anlage) und die Stummschaltung. Das
  **Zahnrad** oben rechts öffnet direkt die Senderverwaltung.
- **Panel-Ansicht:** Klick → Play/Stop, Mausrad → nächster/vorheriger Sender.
- **Tooltip:** aktueller Sender, Status und Lautstärke.
- Die Lautstärke des Betriebssystems bleibt unverändert; der Widget-Regler wirkt
  zusätzlich und nur auf die Wiedergabe dieses Widgets.
- Ein Bluetooth-Lautsprecher muss zuvor in Plasma gekoppelt und verbunden sein,
  damit er in der Geräteliste erscheint. „Systemstandard" folgt der Auswahl im
  Plasma-Lautstärkeapplet. Ist ein gespeichertes Gerät gerade nicht erreichbar,
  wird automatisch der Systemstandard verwendet.

## Hinweise

- Die Sprache stellst du in den Plasma-Systemeinstellungen unter **Region und
  Sprache** ein. Wenn keine unterstützte Sprache gewählt ist, erscheint das
  Widget auf Englisch. Sendernamen und Musiktitel werden nicht übersetzt.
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
    │   └── config.qml
    └── ui/
        ├── main.qml
        ├── stationStorage.js
        ├── IcyMetadata.qml
        ├── FullRepresentation.qml
        ├── CompactRepresentation.qml
        ├── StationBar.qml
        ├── WidgetStyle.qml
        ├── Equalizer.qml
        ├── SongTicker.qml
        └── config/
            ├── ConfigGeneral.qml
            └── StationSearchDialog.qml
```

Englische Texte stehen in den QML-Dateien. Deutsche Übersetzungen pflegst du in
`translations/de.po`; beide Installationswege packen sie automatisch ins Widget.

## Lizenz

GPL-2.0-or-later — siehe [LICENSE](LICENSE).

Autor: Florre
