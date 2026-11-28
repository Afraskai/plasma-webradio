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
    property string statusText: ""
    property int volume: 60
    property bool muted: false
    readonly property string volumeText: i18n("%1%", root.volume)
    readonly property color playbackAccent: root.playing ? "#22c55e"
                                            : (root.connecting ? "#f59e0b" : "#8b93a1")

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
                id: noteTile
                Layout.preferredWidth: 30
                Layout.preferredHeight: 30
                radius: 9
                color: "#171e2a"

                readonly property bool breathe: root.playing && root.animations
                property real glowStrength: 0.24

                Rectangle {
                    anchors.fill: parent
                    radius: noteTile.radius
                    border.color: root.playbackAccent
                    visible: root.playing || root.connecting
                    opacity: noteTile.breathe ? noteTile.glowStrength : 0.24

                    gradient: Gradient {
                        GradientStop { position: 0; color: root.playbackAccent }
                        GradientStop { position: 1; color: noteTile.color }
                    }
                }

                SequentialAnimation {
                    running: noteTile.breathe
                    loops: Animation.Infinite

                    NumberAnimation {
                        target: noteTile
                        property: "glowStrength"
                        from: 0.24
                        to: 0.42
                        duration: 1400
                        easing.type: Easing.InOutSine
                    }
                    NumberAnimation {
                        target: noteTile
                        property: "glowStrength"
                        from: 0.42
                        to: 0.24
                        duration: 1400
                        easing.type: Easing.InOutSine
                    }
                }

                Text {
                    anchors.centerIn: parent
                    text: "\u266b"
                    color: root.playbackAccent
                    font.pixelSize: 19
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Text {
                    text: i18n("Webradio")
                    color: "#e5e7eb"
                    font.bold: true
                    font.pixelSize: 17
                }
                Text {
                    Layout.fillWidth: true
                    text: root.statusText
                    color: root.playbackAccent
                    font.pixelSize: 12
                    elide: Text.ElideRight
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
                    ToolTip.text: i18n("Manage stations…")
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

                Text {
                    Layout.fillWidth: true
                    Layout.topMargin: 8
                    visible: root.stations.length === 0
                    text: i18n("No active stations. Use the settings button to find, add or enable stations.")
                    color: "#8b93a1"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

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
                    ToolTip.text: i18n("Volume: %1", root.volumeText)
                }
            }

            Text {
                Layout.preferredWidth: 42
                horizontalAlignment: Text.AlignRight
                text: root.volumeText
                color: root.muted ? "#8b93a1" : "#e5e7eb"
                font.pixelSize: 12
            }
        }
    }
}
