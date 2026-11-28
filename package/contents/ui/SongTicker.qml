import QtQuick

Item {
    id: root

    property string text: ""
    property bool running: false
    property color color: "#e5e7eb"
    property int fontSize: 11
    property real speed: 28 // Pixel pro Sekunde

    readonly property real contentWidth: measure.implicitWidth
    readonly property bool shouldScroll: root.running && contentWidth > root.width + 4

    clip: true
    implicitHeight: tickerText.implicitHeight

    Text {
        id: measure
        visible: false
        text: root.text
        textFormat: Text.PlainText
        font.pixelSize: root.fontSize
        font.bold: true
    }

    Text {
        id: tickerText
        anchors.verticalCenter: parent.verticalCenter
        width: root.shouldScroll ? root.contentWidth : root.width
        text: root.text
        textFormat: Text.PlainText
        color: root.color
        font.pixelSize: root.fontSize
        font.bold: true
        elide: root.shouldScroll ? Text.ElideNone : Text.ElideRight
    }

    SequentialAnimation {
        id: scrollAnim
        loops: Animation.Infinite
        running: root.shouldScroll

        PauseAnimation {
            duration: 1200
        }
        NumberAnimation {
            target: tickerText
            property: "x"
            from: root.width + 6
            to: -root.contentWidth - 6
            duration: Math.max(2000, (root.contentWidth + root.width + 12) / root.speed * 1000)
        }
        PauseAnimation {
            duration: 1200
        }

        onRunningChanged: {
            if (!running) {
                tickerText.x = 0
            }
        }
    }

    onTextChanged: {
        tickerText.x = 0
    }
}
