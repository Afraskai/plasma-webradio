pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import "../presets.js" as Presets

KCM.SimpleKCM {
    id: cfgRoot

    property alias cfg_stations: stationStore.text
    property alias cfg_animations: animCheck.checked
    property string cfg_disabledPresets: ""

    readonly property var palette: ["#f59e0b", "#ef4444", "#22c55e", "#00d4ff", "#a78bfa"]
    readonly property var presets: Presets.stations()

    QtObject {
        id: internal
        property bool updating: false
        property bool ready: false
    }

    // Versteckter Speicher: KConfigXT schreibt/liest diesen String.
    TextEdit {
        id: stationStore
        visible: false
    }

    ListModel {
        id: stationModel
    }

    function loadFromText() {
        internal.updating = true
        internal.ready = false
        stationModel.clear()
        var lines = String(stationStore.text || "").split("\n")
        for (var i = 0; i < lines.length; ++i) {
            var line = lines[i].trim()
            if (!line) {
                continue
            }
            var parts = line.split("|")
            var color = (parts[2] || "").trim()
            if (!/^#[0-9a-fA-F]{6}$/.test(color)) {
                color = palette[stationModel.count % palette.length]
            }
            stationModel.append({
                name: (parts[0] || "").trim(),
                url: (parts[1] || "").trim(),
                color: color
            })
        }
        internal.ready = true
        internal.updating = false
    }

    function syncStore() {
        internal.updating = true
        var lines = []
        for (var i = 0; i < stationModel.count; ++i) {
            var e = stationModel.get(i)
            var name = String(e.name || "").trim()
            var url = String(e.url || "").trim()
            var color = String(e.color || "").trim()
            if (!/^#[0-9a-fA-F]{6}$/.test(color)) {
                color = palette[i % palette.length]
            }
            if (!name && !url) {
                continue
            }
            lines.push(name + "|" + url + "|" + color)
        }
        stationStore.text = lines.join("\n")
        internal.updating = false
    }

    function updateRow(idx, role, value) {
        if (!internal.ready || internal.updating) {
            return
        }
        var e = stationModel.get(idx)
        if (role === "url" && e.url !== value && isPreset(e.url)) {
            setDisabled(e.url, true)
        }
        e[role] = value
        stationModel.set(idx, e)
        syncStore()
    }

    function isPreset(url) {
        var list = cfgRoot.presets
        for (var i = 0; i < list.length; ++i) {
            if (list[i].url === url) {
                return true
            }
        }
        return false
    }

    function isDisabled(url) {
        return cfg_disabledPresets.split("\n").indexOf(url) !== -1
    }

    function setDisabled(url, disabled) {
        var urls = cfg_disabledPresets.split("\n").filter(function (u) {
            return u !== ""
        })
        var idx = urls.indexOf(url)
        if (disabled && idx === -1) {
            urls.push(url)
        } else if (!disabled && idx !== -1) {
            urls.splice(idx, 1)
        }
        cfg_disabledPresets = urls.join("\n")
    }

    function togglePreset(url, enabled) {
        // Die Zeile bleibt in der Liste sichtbar (ausgegraut), damit sich ein
        // deaktivierter Preset einzeln wieder anschalten lässt. Das Widget
        // filtert deaktivierte URLs beim Laden heraus.
        setDisabled(url, !enabled)
        syncStore()
    }

    function restoreAllPresets() {
        var list = cfgRoot.presets
        for (var i = 0; i < list.length; ++i) {
            setDisabled(list[i].url, false)
            var found = false
            for (var j = 0; j < stationModel.count; ++j) {
                if (stationModel.get(j).url === list[i].url) {
                    found = true
                    break
                }
            }
            if (!found) {
                stationModel.append({
                    name: list[i].name,
                    url: list[i].url,
                    color: list[i].color
                })
            }
        }
        syncStore()
    }

    Component.onCompleted: loadFromText()

    Connections {
        target: cfgRoot
        function onCfg_stationsChanged() {
            // syncStore() schreibt cfg_stations selbst. Ohne diese Wache würde
            // jede Tasteneingabe das Modell neu laden und das Textfeld den
            // Fokus verlieren.
            if (internal.updating) {
                return
            }
            loadFromText()
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            opacity: 0.75
            text: "Ein Sender pro Zeile: Name | Stream-URL | Farbe. Haken bei Vorgabesendern = aktiviert. Tipp: Die Stream-URL findest du auf der Website des Senders (Rechtsklick auf den Player → Linkadresse kopieren) oder über radio-browser.info."
        }

        Repeater {
            model: stationModel

            RowLayout {
                // Mit ComponentBehavior: Bound müssen die vom Repeater
                // injizierten Rollen explizit deklariert werden.
                required property int index
                required property var model

                readonly property bool disabledPreset: cfgRoot.isPreset(model.url) &&
                                                       cfgRoot.isDisabled(model.url)

                Layout.fillWidth: true
                spacing: 6

                // Platzhalter, damit eigene Sender mit den Vorgaben fluchten.
                Item {
                    Layout.preferredWidth: 22
                    Layout.preferredHeight: 24
                    visible: !cfgRoot.isPreset(model.url)
                }

                CheckBox {
                    objectName: "presetCheckBox"
                    Layout.preferredWidth: 22
                    visible: cfgRoot.isPreset(model.url)
                    checked: !cfgRoot.isDisabled(model.url)
                    // toggled() feuert in QQC2 nur bei Mausklick; checkedChanged
                    // deckt auch das Wiederherstellen aller Presets ab.
                    onCheckedChanged: {
                        if (checked !== !cfgRoot.isDisabled(model.url)) {
                            cfgRoot.togglePreset(model.url, checked)
                        }
                    }

                    ToolTip.visible: hovered
                    ToolTip.text: checked ? "Vorgabe-Sender deaktivieren"
                                          : "Vorgabe-Sender aktivieren"
                }

                TextField {
                    id: nameField
                    Layout.fillWidth: true
                    Layout.minimumWidth: 80
                    placeholderText: "Name"
                    text: model.name
                    opacity: disabledPreset ? 0.45 : 1
                    onEditingFinished: cfgRoot.updateRow(index, "name", text)
                }

                TextField {
                    id: urlField
                    Layout.fillWidth: true
                    Layout.minimumWidth: 140
                    placeholderText: "https://…"
                    text: model.url
                    opacity: disabledPreset ? 0.45 : 1
                    onEditingFinished: cfgRoot.updateRow(index, "url", text)
                }

                TextField {
                    id: colorField
                    Layout.preferredWidth: 86
                    placeholderText: "#RRGGBB"
                    text: model.color
                    opacity: disabledPreset ? 0.45 : 1
                    onEditingFinished: cfgRoot.updateRow(index, "color", text)
                }

                Button {
                    objectName: "removeStationButton"
                    Layout.preferredWidth: 32
                    text: "−"
                    opacity: disabledPreset ? 0.45 : 1
                    ToolTip.visible: hovered
                    ToolTip.text: "Sender entfernen"
                    onClicked: {
                        var removedUrl = stationModel.get(index).url
                        if (cfgRoot.isPreset(removedUrl)) {
                            // Beim Vorgabesender genügt das Abhaken; die Zeile
                            // bleibt da, damit man ihn wieder aktivieren kann.
                            cfgRoot.togglePreset(removedUrl, false)
                        } else {
                            stationModel.remove(index)
                            cfgRoot.syncStore()
                        }
                    }
                }
            }
        }

        Button {
            objectName: "addStationButton"
            Layout.alignment: Qt.AlignLeft
            text: "+ Sender hinzufügen"
            onClicked: {
                stationModel.append({
                    name: "",
                    url: "",
                    color: palette[stationModel.count % palette.length]
                })
                syncStore()
            }
        }

        Button {
            objectName: "restorePresetsButton"
            Layout.alignment: Qt.AlignLeft
            text: "Alle Presets wiederherstellen"
            onClicked: cfgRoot.restoreAllPresets()
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#1b2430"
        }

        CheckBox {
            id: animCheck
            Layout.fillWidth: true
            text: "Animation bei Wiedergabe"
        }

        Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            opacity: 0.6
            text: "Die Lautstärke wird direkt im Widget eingestellt und gilt nur für dieses Widget. Stream-Adressen können sich ändern – dann hier anpassen."
        }

        // Sorgt unten für Luft, damit der Rahmen der letzten Zeile nicht
        // am Rand des Einstellungsdialogs abgeschnitten wird.
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 16
        }
    }
}
