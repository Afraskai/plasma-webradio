import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property var stations: []
    property bool autoPreferredHeight: true
    property int currentIndex: 0
    property bool playing: false
    property bool connecting: false
    property bool animations: true
    property string trackTitle: ""
    property string statusText: "Bereit"
    property int volume: 60
    property bool muted: false

    signal toggleRequested(int index)
    signal setVolumeRequested(int value)
    signal muteToggled()
    signal configureRequested()

    // Höhe folgt der Anzahl der Sender, damit die Miniapp beim Entfernen
    // schrumpft und beim Hinzufügen wächst (ohne Bearbeitungsmodus).
    readonly property int preferredAppletHeight: Math.max(220,
        Math.min(Math.ceil(contentLayout.implicitHeight + 2 * contentLayout.anchors.margins), 620))

    Layout.minimumWidth: 260
    Layout.minimumHeight: 180
    Layout.preferredWidth: 320
    Layout.preferredHeight: root.autoPreferredHeight ? root.preferredAppletHeight : 220

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: "#0e1116"
        border.width: 1
        border.color: "#1b2430"
    }

    ColumnLayout {
        id: contentLayout
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 9

            Rectangle {
                Layout.preferredWidth: 30
                Layout.preferredHeight: 30
                radius: 9
                color: "#171e2a"

                Text {
                    anchors.centerIn: parent
                    text: "🎵"
                    font.pixelSize: 15
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Text {
                    text: "Webradio"
                    color: "#e5e7eb"
                    font.bold: true
                    font.pixelSize: 17
                }
                Text {
                    Layout.fillWidth: true
                    text: root.statusText
                    color: root.playing ? "#22c55e" : (root.connecting ? "#f59e0b" : "#8b93a1")
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
            }

            // Sanft atmender Statuspunkt statt schnellem Blinken.
            Item {
                id: statusArea
                Layout.preferredWidth: 18
                Layout.preferredHeight: 18

                readonly property color dotColor: root.playing ? "#22c55e"
                                                   : (root.connecting ? "#f59e0b" : "#4b5563")
                readonly property bool pulse: root.animations && (root.playing || root.connecting)

                Rectangle {
                    id: dotHalo
                    anchors.centerIn: parent
                    width: 8
                    height: 8
                    radius: 4
                    color: statusArea.dotColor
                    opacity: 0

                    // Hin und zurück, kein harter Loop-Sprung.
                    SequentialAnimation {
                        loops: Animation.Infinite
                        running: statusArea.pulse

                        NumberAnimation {
                            target: dotHalo
                            property: "opacity"
                            from: 0.0
                            to: 0.30
                            duration: 900
                            easing.type: Easing.InOutSine
                        }
                        NumberAnimation {
                            target: dotHalo
                            property: "opacity"
                            from: 0.30
                            to: 0.0
                            duration: 900
                            easing.type: Easing.InOutSine
                        }

                        onRunningChanged: {
                            if (!running) {
                                dotHalo.opacity = 0
                            }
                        }
                    }
                    SequentialAnimation {
                        loops: Animation.Infinite
                        running: statusArea.pulse

                        NumberAnimation {
                            target: dotHalo
                            property: "scale"
                            from: 1.0
                            to: 2.2
                            duration: 900
                            easing.type: Easing.InOutSine
                        }
                        NumberAnimation {
                            target: dotHalo
                            property: "scale"
                            from: 2.2
                            to: 1.0
                            duration: 900
                            easing.type: Easing.InOutSine
                        }

                        onRunningChanged: {
                            if (!running) {
                                dotHalo.scale = 1.0
                            }
                        }
                    }
                }

                Rectangle {
                    id: statusDot
                    objectName: "statusDot"
                    anchors.centerIn: parent
                    width: 8
                    height: 8
                    radius: 4
                    color: statusArea.dotColor
                    opacity: 0.85

                    SequentialAnimation {
                        objectName: "statusPulse"
                        loops: Animation.Infinite
                        running: statusArea.pulse

                        NumberAnimation {
                            target: statusDot
                            property: "opacity"
                            from: 0.65
                            to: 1.0
                            duration: 900
                            easing.type: Easing.InOutSine
                        }
                        NumberAnimation {
                            target: statusDot
                            property: "opacity"
                            from: 1.0
                            to: 0.65
                            duration: 900
                            easing.type: Easing.InOutSine
                        }

                        onRunningChanged: {
                            if (!running) {
                                statusDot.opacity = 0.85
                            }
                        }
                    }
                }
            }

            // Zahnrad direkt im Widget: öffnet den Sender-Einstellungsdialog.
            Item {
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24

                Text {
                    anchors.centerIn: parent
                    text: "⚙"
                    font.pixelSize: 15
                    color: gearArea.containsMouse ? "#e5e7eb" : "#8b93a1"
                }

                MouseArea {
                    id: gearArea
                    objectName: "configureButton"
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.configureRequested()

                    ToolTip.visible: containsMouse
                    ToolTip.text: "Sender verwalten …"
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#1b2430"
        }

        Flickable {
            id: flick
            objectName: "stationFlick"
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: contentHeight
            clip: true
            contentWidth: width
            // Etwas Luft unten, damit der Rahmen des letzten Balkens nicht
            // abgeschnitten wird.
            contentHeight: bars.implicitHeight + 10

            ColumnLayout {
                id: bars
                objectName: "stationBars"
                width: flick.width
                spacing: 7

                Repeater {
                    model: root.stations

                    StationBar {
                        Layout.fillWidth: true
                        station: modelData
                        active: index === root.currentIndex
                        playing: root.playing
                        connecting: root.connecting
                        animations: root.animations
                        titleText: active ? root.trackTitle : ""
                        onToggled: root.toggleRequested(index)
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: "#1b2430"
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                text: root.muted ? "🔇" : "🔊"
                font.pixelSize: 15

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.muteToggled()
                }
            }

            // Eigener Regler statt QQC2-Slider: Klicken, Ziehen und Mausrad
            // funktionieren zuverlässig, die Trefferfläche ist 24 px hoch.
            Item {
                id: volumeControl
                Layout.fillWidth: true
                Layout.preferredHeight: 24

                readonly property real fraction: Math.max(0, Math.min(1, root.volume / 100))

                Rectangle {
                    id: track
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    height: 4
                    radius: 2
                    color: "#1e2730"

                    Rectangle {
                        width: parent.width * volumeControl.fraction
                        height: parent.height
                        radius: 2
                        color: root.muted ? "#4b5563" : "#00d4ff"
                    }
                }

                Rectangle {
                    id: knob
                    anchors.verticalCenter: parent.verticalCenter
                    x: Math.max(0, Math.min(volumeControl.width - width,
                                            track.width * volumeControl.fraction - width / 2))
                    width: 14
                    height: 14
                    radius: 7
                    color: root.muted ? "#8b93a1" : "#e5e7eb"
                    border.width: 1
                    border.color: "#0e1116"
                }

                MouseArea {
                    id: volumeArea
                    objectName: "volumeArea"
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    property bool dragging: false

                    function applyX(mx) {
                        var f = Math.max(0, Math.min(1, mx / Math.max(1, volumeControl.width)))
                        root.setVolumeRequested(Math.round(f * 100))
                    }

                    onPressed: function (mouse) {
                        dragging = true
                        mouse.accepted = true
                        applyX(mouse.x)
                    }
                    onPositionChanged: function (mouse) {
                        if (dragging) {
                            applyX(mouse.x)
                        }
                    }
                    onReleased: dragging = false
                    onCanceled: dragging = false
                    onWheel: function (wheel) {
                        var step = wheel.angleDelta.y > 0 ? 5 : -5
                        root.setVolumeRequested(root.volume + step)
                    }

                    ToolTip.visible: containsMouse
                    ToolTip.text: "Lautstärke: " + root.volume + " %"
                }
            }

            Text {
                Layout.preferredWidth: 42
                horizontalAlignment: Text.AlignRight
                text: Math.round(root.volume) + " %"
                color: root.muted ? "#8b93a1" : "#e5e7eb"
                font.pixelSize: 12
            }
        }
    }
}
