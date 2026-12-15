pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import "../stationStorage.js" as StationStorage
import "../translations.js" as Translations

KCM.SimpleKCM {
    id: cfgRoot

    property alias cfg_stations: stationStore.text
    property alias cfg_animations: animCheck.checked
    property string cfg_visualStyle: "glass"
    property int cfg_glassTransparency: 30
    // Der bestehende Konfigurationsschlüssel speichert die URLs aller deaktivierten Sender.
    property string cfg_disabledPresets: ""
    property string cfg_language: "de"

    readonly property string language: String(cfg_language || "de")

    function tr(source) {
        const args = [language, source]
        for (let i = 2; i < arguments.length; ++i) {
            args.push(arguments[i])
        }
        return Translations.t.apply(null, args)
    }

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
        language: cfgRoot.language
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

    function moveStation(from, to) {
        if (from < 0 || from >= stationModel.count || to < 0 || to >= stationModel.count || from === to) {
            return
        }
        stationModel.move(from, to, 1)
        syncStore()
    }

    function sortStationsByName() {
        const currentOrder = []
        for (let index = 0; index < stationModel.count; ++index) {
            currentOrder.push({ index: index, name: stationModel.get(index).name.trim().toLocaleLowerCase() })
        }
        const sortedOrder = currentOrder.slice().sort((first, second) => {
            if (first.name === "") {
                return second.name === "" ? first.index - second.index : 1
            }
            if (second.name === "") {
                return -1
            }
            return first.name.localeCompare(second.name) || first.index - second.index
        })

        // Move the existing rows so each station keeps its fields and any draft row stays editable.
        for (let index = 0; index < sortedOrder.length; ++index) {
            const from = currentOrder.indexOf(sortedOrder[index], index)
            if (from !== index) {
                stationModel.move(from, index, 1)
                currentOrder.splice(from, 1)
                currentOrder.splice(index, 0, sortedOrder[index])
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

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Label {
                text: cfgRoot.tr("Language")
            }

            Item {
                Layout.fillWidth: true
            }

            Label {
                text: "Deutsch"
                opacity: cfgRoot.cfg_language === "en" ? 0.55 : 1
                font.bold: cfgRoot.cfg_language !== "en"
            }

            Switch {
                id: languageSwitch
                objectName: "languageSwitch"
                checked: cfgRoot.cfg_language === "en"
                onCheckedChanged: {
                    const nextLanguage = checked ? "en" : "de"
                    if (cfgRoot.cfg_language !== nextLanguage) {
                        cfgRoot.cfg_language = nextLanguage
                    }
                }
                Accessible.name: cfgRoot.tr("Language")
                ToolTip.visible: hovered
                ToolTip.text: cfgRoot.tr("Switch the widget UI between German and English.")
            }

            Label {
                text: "English"
                opacity: cfgRoot.cfg_language === "en" ? 1 : 0.55
                font.bold: cfgRoot.cfg_language === "en"
            }
        }

        Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            opacity: 0.6
            text: cfgRoot.tr("Switch the widget UI between German and English.")
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#1b2430"
        }

        Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            opacity: 0.75
            text: cfgRoot.tr("Each row contains a station name, stream URL and color. Checked stations appear in the widget. Use “Search for stations…” to add streams from Radio Browser.")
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
                    ToolTip.text: checked ? cfgRoot.tr("Disable station") : cfgRoot.tr("Enable station")
                }

                TextField {
                    id: nameField
                    Layout.fillWidth: true
                    Layout.minimumWidth: 80
                    placeholderText: cfgRoot.tr("Name")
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

                ToolButton {
                    objectName: "moveStationUpButton"
                    Layout.preferredWidth: 28
                    text: "\u2191"
                    enabled: stationRow.index > 0
                    Accessible.name: cfgRoot.tr("Move station up")
                    ToolTip.visible: hovered
                    ToolTip.text: Accessible.name
                    onClicked: cfgRoot.moveStation(stationRow.index, stationRow.index - 1)
                }

                ToolButton {
                    objectName: "moveStationDownButton"
                    Layout.preferredWidth: 28
                    text: "\u2193"
                    enabled: stationRow.index < stationModel.count - 1
                    Accessible.name: cfgRoot.tr("Move station down")
                    ToolTip.visible: hovered
                    ToolTip.text: Accessible.name
                    onClicked: cfgRoot.moveStation(stationRow.index, stationRow.index + 1)
                }

                Button {
                    objectName: "removeStationButton"
                    Layout.preferredWidth: 32
                    text: "−"
                    opacity: stationRow.stationDisabled ? 0.45 : 1
                    ToolTip.visible: hovered
                    ToolTip.text: cfgRoot.tr("Remove station")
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
                text: cfgRoot.tr("Search for stations…")
                onClicked: stationSearch.open()
            }

            Button {
                objectName: "addStationButton"
                text: cfgRoot.tr("+ Add station")
                onClicked: cfgRoot.addStation("", "")
            }

            Button {
                objectName: "sortStationsButton"
                text: cfgRoot.tr("Sort A–Z")
                enabled: stationModel.count > 1
                onClicked: cfgRoot.sortStationsByName()
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#1b2430"
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Label {
                text: cfgRoot.tr("Design")
            }

            ComboBox {
                Layout.fillWidth: true
                model: [cfgRoot.tr("Classic"), cfgRoot.tr("Glass")]
                currentIndex: cfgRoot.cfg_visualStyle === "classic" ? 0 : 1
                onActivated: cfgRoot.cfg_visualStyle = currentIndex === 0 ? "classic" : "glass"
            }
        }

        Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            opacity: 0.6
            text: cfgRoot.tr("Glass follows your Plasma theme. Background blur and transparency depend on your Plasma theme and system settings.")
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Label {
                text: cfgRoot.tr("Glass transparency")
            }

            Slider {
                id: transparencySlider
                Layout.fillWidth: true
                enabled: cfgRoot.cfg_visualStyle !== "classic"
                from: 0
                to: 100
                stepSize: 1
                value: cfgRoot.cfg_glassTransparency
                onMoved: cfgRoot.cfg_glassTransparency = value
            }

            Label {
                Layout.preferredWidth: 36
                horizontalAlignment: Text.AlignRight
                text: cfgRoot.tr("%1%", Math.round(transparencySlider.value))
            }
        }

        Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            opacity: 0.6
            text: cfgRoot.tr("Higher values reveal more of the background. Only the inner surfaces change; the outer Plasma frame and blur stay unchanged.")
        }

        CheckBox {
            id: animCheck
            Layout.fillWidth: true
            text: cfgRoot.tr("Animate during playback")
        }

        Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            opacity: 0.6
            text: cfgRoot.tr("Volume is set directly in the widget and only affects this widget. If a stream URL changes, update it here.")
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
