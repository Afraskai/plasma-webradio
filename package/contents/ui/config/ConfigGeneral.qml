pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import "../stationStorage.js" as StationStorage

KCM.SimpleKCM {
    id: cfgRoot

    property alias cfg_stations: stationStore.text
    property alias cfg_animations: animCheck.checked
    // Der bestehende Konfigurationsschlüssel speichert die URLs aller deaktivierten Sender.
    property string cfg_disabledPresets: ""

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

    StationSearchDialog {
        id: stationSearch
        existingUrls: StationStorage.parseStations(cfgRoot.cfg_stations, true)
            .map(station => station.url).filter(url => url !== "")
        onStationSelected: function (name, streamUrl) {
            cfgRoot.addStation(name, streamUrl)
        }
    }

    function addStation(name, url) {
        stationModel.append({
            name: name,
            url: url,
            color: StationStorage.defaultColor(stationModel.count)
        })
        syncStore()
    }

    function loadFromText() {
        internal.updating = true
        internal.ready = false
        stationModel.clear()
        // Unvollständige Zeilen bleiben im Dialog bearbeitbar.
        for (const station of StationStorage.parseStations(stationStore.text, true)) {
            stationModel.append(station)
        }
        internal.ready = true
        internal.updating = false
    }

    function syncStore() {
        internal.updating = true
        var lines = []
        for (var i = 0; i < stationModel.count; ++i) {
            const line = StationStorage.serializeStation(stationModel.get(i), i)
            if (line) {
                lines.push(line)
            }
        }
        stationStore.text = lines.join("\n")
        internal.updating = false
    }

    function updateRow(idx, role, value) {
        if (!internal.ready || internal.updating) {
            return
        }
        const previousUrl = stationModel.get(idx).url
        const newValue = role === "url" ? value.trim() : value
        stationModel.setProperty(idx, role, newValue)
        if (role === "url" && previousUrl !== newValue) {
            forgetUnusedUrl(previousUrl)
        }
        syncStore()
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

    function hasStationUrl(url) {
        for (let index = 0; index < stationModel.count; ++index) {
            if (stationModel.get(index).url === url) {
                return true
            }
        }
        return false
    }

    function forgetUnusedUrl(url) {
        if (url && isDisabled(url) && !hasStationUrl(url)) {
            setDisabled(url, false)
        }
    }

    function removeStation(index) {
        const url = stationModel.get(index).url
        stationModel.remove(index)
        forgetUnusedUrl(url)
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
            text: "Ein Sender pro Zeile: Name | Stream-URL | Farbe. Ein Haken bedeutet, dass der Sender im Widget erscheint. Über „Sender suchen …“ kannst du Streams direkt aus Radio Browser übernehmen."
        }

        Repeater {
            model: stationModel

            RowLayout {
                id: stationRow

                // Mit ComponentBehavior: Bound müssen die vom Repeater
                // injizierten Rollen explizit deklariert werden.
                required property int index
                required property var model

                readonly property bool stationDisabled: cfgRoot.isDisabled(model.url)

                Layout.fillWidth: true
                spacing: 6

                CheckBox {
                    objectName: "stationCheckBox"
                    Layout.preferredWidth: 22
                    enabled: stationRow.model.url !== ""
                    checked: enabled && !stationRow.stationDisabled
                    onToggled: cfgRoot.setDisabled(stationRow.model.url, !checked)

                    Accessible.name: stationRow.model.name
                    ToolTip.visible: hovered
                    ToolTip.text: checked ? "Sender deaktivieren" : "Sender aktivieren"
                }

                TextField {
                    id: nameField
                    Layout.fillWidth: true
                    Layout.minimumWidth: 80
                    placeholderText: "Name"
                    text: model.name
                    opacity: stationRow.stationDisabled ? 0.45 : 1
                    onEditingFinished: cfgRoot.updateRow(index, "name", text)
                }

                TextField {
                    id: urlField
                    Layout.fillWidth: true
                    Layout.minimumWidth: 140
                    placeholderText: "https://…"
                    text: model.url
                    opacity: stationRow.stationDisabled ? 0.45 : 1
                    onEditingFinished: cfgRoot.updateRow(index, "url", text)
                }

                TextField {
                    id: colorField
                    Layout.preferredWidth: 86
                    placeholderText: "#RRGGBB"
                    text: model.color
                    opacity: stationRow.stationDisabled ? 0.45 : 1
                    onEditingFinished: cfgRoot.updateRow(index, "color", text)
                }

                Button {
                    objectName: "removeStationButton"
                    Layout.preferredWidth: 32
                    text: "−"
                    opacity: stationRow.stationDisabled ? 0.45 : 1
                    ToolTip.visible: hovered
                    ToolTip.text: "Sender entfernen"
                    onClicked: cfgRoot.removeStation(stationRow.index)
                }
            }
        }

        Flow {
            Layout.alignment: Qt.AlignLeft
            Layout.fillWidth: true
            spacing: 6

            Button {
                objectName: "searchStationButton"
                text: "Sender suchen …"
                onClicked: stationSearch.open()
            }

            Button {
                objectName: "addStationButton"
                text: "+ Sender hinzufügen"
                onClicked: cfgRoot.addStation("", "")
            }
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
