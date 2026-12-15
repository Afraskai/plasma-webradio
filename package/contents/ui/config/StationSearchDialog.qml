pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../translations.js" as Translations

Dialog {
    id: dialog

    property var existingUrls: []
    signal stationSelected(string name, string streamUrl)

    property var results: []
    property string language: "de"
    property string message: tr("Enter at least two characters to search for a station.")
    property var request: null
    readonly property var mirrors: [
        "https://all.api.radio-browser.info",
        "https://de2.api.radio-browser.info"
    ]

    function tr(source) {
        const args = [dialog.language, source]
        for (let i = 2; i < arguments.length; ++i) {
            args.push(arguments[i])
        }
        return Translations.t.apply(null, args)
    }

    title: dialog.tr("Search for stations")
    objectName: "stationSearchDialog"
    modal: true
    parent: Overlay.overlay
    anchors.centerIn: parent
    width: Math.min(560, parent ? parent.width - 24 : 560)
    height: Math.min(440, parent ? parent.height - 24 : 440)
    footer: DialogButtonBox {
        Button {
            text: dialog.tr("Close")
            DialogButtonBox.buttonRole: DialogButtonBox.RejectRole
        }
    }
    onOpened: searchField.forceActiveFocus()
    onClosed: {
        if (dialog.request) {
            dialog.cancelRequest()
            dialog.message = dialog.tr("Search canceled.")
        }
    }
    Component.onDestruction: dialog.cancelRequest()

    function search() {
        const term = searchField.text.trim()
        if (term.length < 2 || dialog.request) {
            return
        }

        dialog.results = []
        dialog.message = dialog.tr("Searching…")
        dialog.searchMirror(term, 0)
    }

    function searchMirror(term, mirrorIndex) {
        if (mirrorIndex >= dialog.mirrors.length) {
            dialog.message = dialog.tr("Radio Browser is currently unavailable. Please try again later.")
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
            pending.setRequestHeader("User-Agent", "Plasma-WebRadio/0.1.0")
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
                dialog.message = dialog.results.length ? "" : dialog.tr("No matching stations found.")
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
                details.push(dialog.tr("%1 kbit/s", station.bitrate))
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
                placeholderText: dialog.tr("Enter station name")
                Accessible.name: dialog.tr("Station name")
                maximumLength: 120
                onAccepted: dialog.search()
            }

            Button {
                objectName: "submitStationSearchButton"
                text: dialog.tr("Search")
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
                        text: resultRow.alreadyAdded ? dialog.tr("Already in the list") : dialog.tr("Add")
                        enabled: !resultRow.alreadyAdded
                        onClicked: dialog.stationSelected(resultRow.modelData.name, resultRow.modelData.url)
                    }
                }
            }
        }

        Label {
            Layout.fillWidth: true
            text: dialog.tr("Source: Radio Browser")
            opacity: 0.65
        }
    }
}
