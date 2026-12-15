import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "translations.js" as Translations

Item {
    id: root

    property var stations: []
    property int currentIndex: 0
    property bool playing: false
    property bool connecting: false
    property bool animations: true
    property bool glassStyle: true
    property int glassTransparency: 30
    property string trackTitle: ""
    property string statusText: ""
    property string language: "de"

    signal toggleRequested()
    signal cycleRequested(int delta)

    function tr(source) {
        const args = [root.language, source]
        for (let i = 2; i < arguments.length; ++i) {
            args.push(arguments[i])
        }
        return Translations.t.apply(null, args)
    }

    Layout.minimumWidth: 78
    Layout.preferredWidth: 110
    Layout.minimumHeight: 28
    Layout.preferredHeight: 30

    readonly property var station: (root.currentIndex >= 0 && root.currentIndex < root.stations.length)
                                   ? root.stations[root.currentIndex] : null
    readonly property color accent: {
        var configuredColor = root.station ? String(root.station.color || "") : "";
        return /^#[0-9a-fA-F]{6}$/.test(configuredColor) ? configuredColor : widgetStyle.accent;
    }
    readonly property bool animated: root.animations && (root.playing || root.connecting)

    WidgetStyle {
        id: widgetStyle
        glass: root.glassStyle
        glassTransparency: root.glassTransparency
    }

    Rectangle {
        anchors.fill: parent
        radius: Math.min(width, height) / 2.2
        color: widgetStyle.compactBackground
        border.width: 1
        border.color: widgetStyle.compactBorder
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 5
        spacing: 5

        Rectangle {
            id: dot
            Layout.preferredWidth: 7
            Layout.preferredHeight: 7
            radius: 3.5
            color: root.accent
            opacity: root.animated ? 1 : 0.6

            SequentialAnimation {
                loops: Animation.Infinite
                running: root.animated

                NumberAnimation {
                    target: dot
                    property: "opacity"
                    from: 0.65
                    to: 1.0
                    duration: 900
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    target: dot
                    property: "opacity"
                    from: 1.0
                    to: 0.65
                    duration: 900
                    easing.type: Easing.InOutSine
                }

                onRunningChanged: {
                    if (!running) {
                        dot.opacity = 0.6
                    }
                }
            }
        }

        Equalizer {
            Layout.preferredWidth: implicitWidth
            visible: root.animated
            running: root.animated
            accent: root.accent
            barCount: 3
            maxHeight: 8
        }

        Text {
            Layout.fillWidth: true
            text: root.station ? root.station.name : root.tr("Plasma WebRadio")
            color: root.animated ? widgetStyle.strongText : widgetStyle.text
            font.bold: true
            font.pixelSize: 11
            elide: Text.ElideRight
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggleRequested()

        onWheel: function (wheel) {
            if (wheel.angleDelta.y > 0) {
                root.cycleRequested(1)
            } else if (wheel.angleDelta.y < 0) {
                root.cycleRequested(-1)
            }
        }

        ToolTip.visible: containsMouse
        ToolTip.text: root.tr("%1 · %2", root.station ? root.station.name : root.tr("Plasma WebRadio"), root.statusText)
    }
}
