pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Dialog {
    id: dialog

    property var existingUrls: []
    signal stationSelected(string name, string streamUrl)

    property var results: []
    property string message: qsTr("Gib mindestens zwei Zeichen ein, um nach einem Sender zu suchen.")
    property var request: null
    readonly property var mirrors: [
        "https://all.api.radio-browser.info",
        "https://de2.api.radio-browser.info"
    ]

    title: qsTr("Sender suchen")
    objectName: "stationSearchDialog"
    modal: true
    parent: Overlay.overlay
    anchors.centerIn: parent
    width: Math.min(560, parent ? parent.width - 24 : 560)
    height: Math.min(440, parent ? parent.height - 24 : 440)
    standardButtons: Dialog.Close
    onOpened: searchField.forceActiveFocus()
    onClosed: {
        if (dialog.request) {
            dialog.cancelRequest()
            dialog.message = qsTr("Suche abgebrochen.")
        }
    }
    Component.onDestruction: dialog.cancelRequest()

    function search() {
        const term = searchField.text.trim()
        if (term.length < 2 || dialog.request) {
            return
        }

        dialog.results = []
        dialog.message = qsTr("Suche läuft …")
        dialog.searchMirror(term, 0)
    }

    function searchMirror(term, mirrorIndex) {
        if (mirrorIndex >= dialog.mirrors.length) {
            dialog.message = qsTr("Radio Browser ist gerade nicht erreichbar. Bitte versuche es später erneut.")
            return
        }

        const pending = new XMLHttpRequest()
        dialog.request = pending
        const retry = () => {
            dialog.cancelRequest()
            dialog.searchMirror(term, mirrorIndex + 1)
        }
        timeout.retry = retry

        try {
            const query = "?name=" + encodeURIComponent(term)
                + "&hidebroken=true&order=clickcount&reverse=true&limit=30"
            pending.open("GET", dialog.mirrors[mirrorIndex] + "/json/stations/search" + query)
            pending.setRequestHeader("User-Agent", "Webradio-Plasmoid/0.1.0")
            pending.onreadystatechange = () => {
                if (pending !== dialog.request || pending.readyState !== XMLHttpRequest.DONE) {
                    return
                }
                if (pending.status !== 200) {
                    retry()
                    return
                }

                try {
                    dialog.results = dialog.parseResults(JSON.parse(pending.responseText))
                } catch (error) {
                    retry()
                    return
                }
                dialog.cancelRequest()
                dialog.message = dialog.results.length ? "" : qsTr("Keine passenden Sender gefunden.")
            }
            timeout.start()
            pending.send()
        } catch (error) {
            retry()
        }
    }

    function cancelRequest() {
        timeout.stop()
        timeout.retry = null
        if (dialog.request) {
            const pending = dialog.request
            dialog.request = null
            pending.onreadystatechange = null
            pending.abort()
        }
    }

    function streamUrl(value) {
        const url = typeof value === "string" ? value.trim() : ""
        return /^https?:\/\/[^/?#\s|<>\\]+[^\s|<>\\]*$/i.test(url) ? url : ""
    }

    function parseResults(stations) {
        if (!Array.isArray(stations)) {
            throw new Error("Expected a Radio Browser station list")
        }
        const results = []
        for (const station of stations.slice(0, 30)) {
            if (!station || typeof station.name !== "string") {
                continue
            }
            // Keine Speichertrennzeichen oder Markup in importierten Namen.
            const name = station.name.replace(/[|\r\n<>]/g, " ").trim()
            const originalUrl = dialog.streamUrl(station.url)
            const url = dialog.streamUrl(station.url_resolved) || originalUrl
            if (!name || !url || results.some(result => result.url === url)) {
                continue
            }
            const details = [station.country, station.codec]
                .filter(value => typeof value === "string" && value.trim())
            if (Number.isFinite(station.bitrate) && station.bitrate > 0) {
                details.push(qsTr("%1 kbit/s").arg(station.bitrate))
            }
            results.push({ name: name, url: url, originalUrl: originalUrl, details: details.join(" · ") })
        }
        return results
    }

    Timer {
        id: timeout
        property var retry: null
        interval: 5000
        onTriggered: {
            if (retry) {
                retry()
            }
        }
    }

    contentItem: ColumnLayout {
        spacing: 10

        RowLayout {
            TextField {
                id: searchField
                objectName: "stationSearchField"
                Layout.fillWidth: true
                placeholderText: qsTr("Sendername eingeben")
                Accessible.name: qsTr("Sendername")
                maximumLength: 120
                onAccepted: dialog.search()
            }

            Button {
                objectName: "submitStationSearchButton"
                text: qsTr("Suchen")
                enabled: searchField.text.trim().length >= 2 && !dialog.request
                onClicked: dialog.search()
            }
        }

        Label {
            Layout.fillWidth: true
            text: dialog.message
            visible: text !== ""
            wrapMode: Text.WordWrap
        }

        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth

            ListView {
                objectName: "stationSearchResults"
                clip: true
                spacing: 4
                model: dialog.results

                delegate: RowLayout {
                    id: resultRow
                    required property var modelData
                    readonly property bool alreadyAdded: dialog.existingUrls.indexOf(modelData.url) !== -1
                        || dialog.existingUrls.indexOf(modelData.originalUrl) !== -1
                    width: ListView.view ? ListView.view.width : 0

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0

                        Label {
                            Layout.fillWidth: true
                            text: resultRow.modelData.name
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                        }

                        Label {
                            Layout.fillWidth: true
                            text: resultRow.modelData.details
                            textFormat: Text.PlainText
                            elide: Text.ElideRight
                            opacity: 0.75
                            visible: text !== ""
                        }
                    }

                    Button {
                        objectName: "acceptStationButton"
                        text: resultRow.alreadyAdded ? qsTr("Schon in der Liste") : qsTr("Übernehmen")
                        enabled: !resultRow.alreadyAdded
                        onClicked: dialog.stationSelected(resultRow.modelData.name, resultRow.modelData.url)
                    }
                }
            }
        }

        Label {
            Layout.fillWidth: true
            text: qsTr("Quelle: Radio Browser")
            opacity: 0.65
        }
    }
}
