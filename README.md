# Plasma WebRadio

**English** | [Deutsch](README.de.md)

A small widget for **KDE Plasma 6** that plays internet radio streams directly
from your desktop or panel. It uses Qt 6's built-in `MediaPlayer` and
`AudioOutput` from Qt Multimedia. It needs no external player or background
process and is not tied to a particular machine or user account.

Available on the [KDE Store](https://store.kde.org/p/2383003/).

## Screenshots

### Main View

![Plasma WebRadio with a station list and volume control](images/webradio_main_glass.png)

### Settings

![Station management in the settings dialog](images/webradio_settings.png)

### Station Search

![Dialog for finding internet radio stations](images/webradio_search.png)

## Features

- Stations appear as colored bars: **click a bar to start or stop playback**
- Add, remove, and recolor stations in the settings
- Sort stations manually or alphabetically
- Enable or disable stations individually; no stations are preconfigured
- Adjust volume directly in the widget without affecting system volume
- Select the audio output device by clicking the speaker icon, including mute;
  the selection survives a restart
- Subtle playback animations: a pulsing equalizer, a note icon glowing in the
  Plasma accent color (green in Classic mode), and a slowly scrolling track
  title when the stream provides one
- The widget height adjusts to the number of stations
- Compact panel view: click to play or stop, scroll to switch stations
- Switchable design: **Glass** (default) follows Plasma colors and native
  background effects; **Classic** restores the original dark appearance
- English and German interface, based on your preferred Plasma language
- No autoplay after login

## Requirements

- KDE Plasma 6
- Qt 6 Multimedia **including the QML module**. Example packages:
  - Arch Linux: `qt6-multimedia`, `qt6-multimedia-ffmpeg`
  - Debian / Ubuntu: `qml6-module-qtmultimedia` (plus a multimedia backend)
- For command-line installation: `kpackagetool6` (from `kpackage-tools`)
- For `package.sh` and `install.sh`: `msgfmt` (from `gettext`)
- For `package.sh`: `python3`

## Installation

### Option 1: KDE Store (recommended)

Install the widget directly from the
[KDE Store](https://store.kde.org/p/2383003/), or right-click the desktop and
choose **Enter Edit Mode → Add Widgets... → Get New Widgets... →
Download New Plasma Widgets**, then search for **Plasma WebRadio**.

### Option 2: Graphical Interface (local file)

Download the latest `.plasmoid` package from
[GitHub Releases](https://github.com/Afraskai/plasma-webradio/releases/latest).

Then:

1. Right-click the desktop and choose **Enter Edit Mode**.
2. Select **Add Widgets...**.
3. Go to **Get New Widgets...** and choose **Install From Local File...**.
4. Select the downloaded `.plasmoid` file.

The widget is then listed as **Plasma WebRadio**.

### Option 3: Command Line (from source)

```bash
./install.sh
```

This installs or updates the package for the current user and restarts
`plasmashell`.

### Building the Package Yourself

If you have downloaded the source code, you can create the `.plasmoid` package
by running:

```bash
./package.sh
```

The package is created in the project directory.

## Configuration

Click the **gear icon in the top-right corner of the widget**. Alternatively,
right-click the widget, open its settings, and select **General**.

| Setting | What it does |
|---|---|
| Station list | One station per row: `Name \| URL \| #RRGGBB` |
| Checkbox | Enables or disables that station in the widget |
| **Search for stations...** | Searches by station name and adds results from Radio Browser |
| **+ Add station** / remove button | Adds or removes rows |
| Up / down buttons | Move a station up or down in the list |
| **Sort A-Z** | Sorts stations by name |
| **Design** | **Glass** (default) follows your Plasma theme; **Classic** restores the original dark appearance |
| **Glass transparency** | Adjusts the inner glass surfaces from 0 to 100%; higher values reveal more of the background |
| **Animate during playback** | Toggles the equalizer, note icon animation, and scrolling text |

The widget uses the new order after you select **Apply** or **OK**.
In Glass mode, blur, transparency, and the outer frame depend on your Plasma
theme and system settings. The compact panel view uses a translucent surface
over the panel background.

**Station search:** Your search term is sent to the
[free Radio Browser API](https://api.radio-browser.info/) only when you select
**Search** or press Enter. Select **Add** to put the station name and stream URL
in the list, then select **Apply** or **OK** to save it. No account is required.

**Adding stations manually:** You can often find the stream URL on the station's
website by right-clicking its embedded player and copying the link address.
You can also search [radio-browser.info](https://www.radio-browser.info/) and use
**Copy Stream URL** for a station. Some stations offer multiple formats
(MP3/AAC); try them to see which works in Plasma.

New widgets start with an empty station list. Updates preserve saved stations.
Disabled stations stay in the settings as dimmed rows but do not appear in the
widget.

## Usage

- **Desktop view:** Click a station bar to play or stop. Use the slider or
  scroll over it to adjust the volume. The **speaker icon** opens the list of
  audio output devices (e.g. a Bluetooth speaker) and the mute option. The **gear
  icon** in the top-right corner opens the station settings.
- **Panel view:** Click to play or stop. Scroll to select the next or previous
  station.
- **Tooltip:** Shows the current station, playback status, and volume.
- The widget's volume control affects only its own playback and leaves the
  system volume unchanged.
- A Bluetooth speaker must be paired and connected in Plasma before it appears
  in the device list. **System default** follows the choice made in Plasma's
  volume applet. If a saved device is unavailable, the widget falls back to the
  system default automatically.

## Notes

- Set your language in Plasma System Settings under **Region & Language**. The
  widget falls back to English if your preferred language is not supported.
  Station names and track titles are not translated.
- The widget grows or shrinks as you add or remove stations. Its width stays
  the same.
- Radio streams are live, so there is no timeline or seeking.
- The widget reads track titles from Qt Multimedia and from ICY metadata in the
  active HTTP(S) stream. The ICY check briefly opens a separate connection to
  the same station every 30 seconds. If no title is available, the widget shows
  the hostname.
- If the `import QtMultimedia` statement fails because the module is not found,
  install the Qt Multimedia QML module listed under Requirements.

## Project Structure

```text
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

English text lives in the QML files. German translations are maintained in
`translations/de.po`; both installation methods bundle them with the widget.

## License

GPL-2.0-or-later. See [LICENSE](LICENSE).

Author: Florre
