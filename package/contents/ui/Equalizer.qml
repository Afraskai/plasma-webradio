import QtQuick

Item {
    id: root

    property bool running: false
    property color accent: "#f59e0b"
    property int barCount: 4
    property int barWidth: 3
    property int barSpacing: 3
    property int minHeight: 3
    property int maxHeight: 10

    implicitWidth: barCount * barWidth + (barCount - 1) * barSpacing
    implicitHeight: maxHeight

    Repeater {
        model: root.barCount

        Rectangle {
            id: bar
            anchors.bottom: parent.bottom
            x: index * (root.barWidth + root.barSpacing)
            width: root.barWidth
            height: root.minHeight
            radius: 1
            color: root.accent
            opacity: 0.95

            // Sanftes Atmen, kein Springen: hoch und wieder runter,
            // versetzt pro Balken, mit Easing.InOutSine.
            SequentialAnimation {
                loops: Animation.Infinite
                running: root.running

                PauseAnimation {
                    duration: index * 120
                }
                NumberAnimation {
                    target: bar
                    property: "height"
                    from: root.minHeight
                    to: root.maxHeight - (index % 2) * 2
                    duration: 900 + index * 170
                    easing.type: Easing.InOutSine
                }
                NumberAnimation {
                    target: bar
                    property: "height"
                    from: root.maxHeight - (index % 2) * 2
                    to: root.minHeight
                    duration: 900 + index * 170
                    easing.type: Easing.InOutSine
                }

                onRunningChanged: {
                    if (!running) {
                        bar.height = root.minHeight
                    }
                }
            }
        }
    }
}
