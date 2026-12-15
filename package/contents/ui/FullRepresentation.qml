import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "translations.js" as Translations

Item {
    id: root

    property var stations: []
    property bool autoPreferredHeight: true
    property int currentIndex: 0
    property bool playing: false
    property bool connecting: false
    property bool animations: true
    property bool glassStyle: true
    property int glassTransparency: 30
    property string trackTitle: ""
    property string statusText: ""
    property int volume: 60
    property bool muted: false
    property var audioDevices: []
    property string audioDeviceId: ""
    property string audioDeviceLabel: ""
    property string language: "de"
    readonly property string volumeText: root.tr("%1%", root.volume)

    function tr(source) {
        const args = [root.language, source]
        for (let i = 2; i < arguments.length; ++i) {
            args.push(arguments[i])
        }
        return Translations.t.apply(null, args)
    }
    readonly property color playbackAccent: root.playing
                                            ? (root.glassStyle ? widgetStyle.accent : "#22c55e")
                                            : (root.connecting ? "#f59e0b" : widgetStyle.secondaryText)

    signal toggleRequested(int index)
    signal setVolumeRequested(int value)
    signal muteToggled()
    signal audioDeviceSelected(string id)
    signal configureRequested()

    // Höhe folgt der Anzahl der Sender, damit die Miniapp beim Entfernen
    // schrumpft und beim Hinzufügen wächst (ohne Bearbeitungsmodus).
    readonly property int preferredAppletHeight: Math.max(220,
        Math.min(Math.ceil(contentLayout.implicitHeight + 2 * contentLayout.anchors.margins), 620))

    Layout.minimumWidth: 260
    Layout.minimumHeight: 180
    Layout.preferredWidth: 320
    Layout.preferredHeight: root.autoPreferredHeight ? root.preferredAppletHeight : 220

    WidgetStyle {
        id: widgetStyle
        glass: root.glassStyle
        glassTransparency: root.glassTransparency
    }

    Rectangle {
        anchors.fill: parent
        radius: 14
        color: widgetStyle.widgetBackground
        border.width: 1
        border.color: widgetStyle.widgetBorder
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
                radius: widgetStyle.noteRadius
                color: widgetStyle.noteBackground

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
                    text: root.tr("Plasma WebRadio")
                    color: widgetStyle.text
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
                    color: gearArea.containsMouse ? widgetStyle.text : widgetStyle.secondaryText
                }

                MouseArea {
                    id: gearArea
                    objectName: "configureButton"
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.configureRequested()

                    ToolTip.visible: containsMouse
                    ToolTip.text: root.tr("Manage stations…")
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: widgetStyle.separator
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
                    text: root.tr("No active stations. Use the settings button to find, add or enable stations.")
                    color: widgetStyle.secondaryText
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
                        glassStyle: root.glassStyle
                        glassTransparency: root.glassTransparency
                        titleText: active ? root.trackTitle : ""
                        onToggled: root.toggleRequested(index)
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: widgetStyle.separator
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Item {
                id: speakerButton
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24

                Text {
                    anchors.centerIn: parent
                    text: root.muted ? "🔇" : "🔊"
                    font.pixelSize: 15
                    color: speakerArea.containsMouse || devicePopup.opened ? widgetStyle.text : widgetStyle.secondaryText
                }

                MouseArea {
                    id: speakerArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: devicePopup.open()

                    ToolTip.visible: containsMouse && !devicePopup.opened
                    ToolTip.text: root.tr("Audio output: %1", root.audioDeviceLabel)
                }

                Popup {
                    id: devicePopup
                    x: 0
                    y: -implicitHeight - 8
                    width: Math.max(240, speakerButton.width)
                    modal: false
                    focus: true
                    padding: 0
                    closePolicy: Popup.CloseOnPressOutside | Popup.CloseOnEscape

                    background: Rectangle {
                        color: widgetStyle.popupBackground
                        border.width: 1
                        border.color: widgetStyle.popupBorder
                        radius: widgetStyle.popupRadius
                    }

                    contentItem: ColumnLayout {
                        spacing: 2

                        Text {
                            Layout.fillWidth: true
                            Layout.leftMargin: 9
                            Layout.topMargin: 7
                            Layout.bottomMargin: 3
                            text: root.tr("Audio output")
                            color: widgetStyle.secondaryText
                            font.bold: true
                            font.pixelSize: 11
                        }

                        Repeater {
                            model: root.audioDevices

                            delegate: Item {
                                id: deviceRow
                                required property var modelData
                                readonly property bool selected: String(deviceRow.modelData.id) === String(root.audioDeviceId)

                                Layout.fillWidth: true
                                Layout.preferredHeight: 26

                                Rectangle {
                                    anchors.fill: parent
                                    radius: 5
                                    color: deviceRow.selected ? widgetStyle.popupSelected
                                         : (deviceArea.containsMouse ? widgetStyle.popupHover : "transparent")
                                }

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 9
                                    anchors.rightMargin: 8
                                    spacing: 6

                                    Text {
                                        Layout.fillWidth: true
                                        text: deviceRow.modelData.name
                                        color: deviceRow.selected ? widgetStyle.accent : widgetStyle.text
                                        font.pixelSize: 12
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        visible: deviceRow.selected
                                        text: "✓"
                                        color: widgetStyle.accent
                                        font.pixelSize: 12
                                    }
                                }

                                MouseArea {
                                    id: deviceArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.audioDeviceSelected(deviceRow.modelData.id)
                                        devicePopup.close()
                                    }
                                }
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            visible: root.audioDevices.length <= 1
                            text: root.tr("No audio devices found.")
                            color: widgetStyle.secondaryText
                            font.pixelSize: 11
                            wrapMode: Text.WordWrap
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.leftMargin: 6
                            Layout.rightMargin: 6
                            Layout.preferredHeight: 1
                            color: widgetStyle.popupBorder
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 26

                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 9
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.muted ? root.tr("Unmute") : root.tr("Mute")
                                color: muteArea.containsMouse ? widgetStyle.text : widgetStyle.secondaryText
                                font.pixelSize: 12
                            }

                            MouseArea {
                                id: muteArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.muteToggled()
                            }
                        }
                    }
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
                    color: widgetStyle.sliderTrack

                    Rectangle {
                        width: parent.width * volumeControl.fraction
                        height: parent.height
                        radius: 2
                        color: root.muted ? widgetStyle.mutedAccent : widgetStyle.accent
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
                    color: root.muted ? widgetStyle.secondaryText : widgetStyle.text
                    border.width: 1
                    border.color: widgetStyle.knobBorder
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
                    ToolTip.text: root.tr("Volume: %1", root.volumeText)
                }
            }

            Text {
                Layout.preferredWidth: 42
                horizontalAlignment: Text.AlignRight
                text: root.volumeText
                color: root.muted ? widgetStyle.secondaryText : widgetStyle.text
                font.pixelSize: 12
            }
        }
    }
}
