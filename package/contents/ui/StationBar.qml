import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property var station: ({})
    property bool active: false
    property bool playing: false
    property bool connecting: false
    property bool animations: true
    property bool glassStyle: true
    property int glassTransparency: 30
    property string titleText: ""

    signal toggled()

    Layout.fillWidth: true
    Layout.preferredHeight: 52
    Layout.minimumHeight: 52

    readonly property color accent: {
        var configuredColor = root.station ? String(root.station.color || "") : "";
        return /^#[0-9a-fA-F]{6}$/.test(configuredColor) ? configuredColor : widgetStyle.accent;
    }
    readonly property bool animated: root.active && root.animations &&
                                     (root.playing || root.connecting)

    function hostOf(url) {
        var s = String(url || "");
        var m = s.match(/^https?:\/\/([^\/]+)/i);
        return m ? m[1] : s;
    }

    WidgetStyle {
        id: widgetStyle
        glass: root.glassStyle
        glassTransparency: root.glassTransparency
    }

    Rectangle {
        id: bar
        anchors.fill: parent
        radius: widgetStyle.cardRadius
        color: root.active ? widgetStyle.activeCardBackground : widgetStyle.cardBackground
        border.width: 1
        border.color: widgetStyle.cardBorder
    }

    Rectangle {
        anchors.fill: bar
        radius: bar.radius
        color: "transparent"
        border.width: 1
        border.color: root.accent
        opacity: 0.35
        visible: root.active
    }

    Rectangle {
        id: stripe
        anchors.left: bar.left
        anchors.top: bar.top
        anchors.bottom: bar.bottom
        anchors.topMargin: widgetStyle.stripeInset
        anchors.bottomMargin: widgetStyle.stripeInset
        width: 5
        radius: widgetStyle.stripeRadius
        color: root.accent
        opacity: root.active ? 1 : 0.5
    }

    ColumnLayout {
        anchors.left: stripe.right
        anchors.leftMargin: 12
        anchors.right: controls.left
        anchors.rightMargin: 8
        anchors.top: bar.top
        anchors.bottom: bar.bottom
        anchors.topMargin: 6
        anchors.bottomMargin: 6
        spacing: 1

        Text {
            Layout.fillWidth: true
            text: root.station ? root.station.name : ""
            color: root.active ? widgetStyle.strongText : widgetStyle.text
            font.bold: true
            font.pixelSize: 14
            elide: Text.ElideRight
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 14
            clip: true

            SongTicker {
                id: ticker
                anchors.fill: parent
                visible: root.active && root.titleText !== ""
                text: root.titleText
                running: root.animated
                color: root.accent
                fontSize: 11
            }

            Text {
                anchors.fill: parent
                visible: !ticker.visible
                verticalAlignment: Text.AlignVCenter
                text: root.hostOf(root.station ? root.station.url : "")
                color: widgetStyle.secondaryText
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }
    }

    Item {
        id: controls
        anchors.right: bar.right
        anchors.rightMargin: 12
        anchors.verticalCenter: bar.verticalCenter
        width: 44
        height: 22

        Equalizer {
            objectName: "stationEqualizer"
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            visible: root.animated
            running: root.animated
            accent: root.accent
        }

        Text {
            objectName: "playPauseIcon"
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: (root.active && (root.playing || root.connecting)) ? "■" : "▶"
            color: root.active ? root.accent : widgetStyle.secondaryText
            font.pixelSize: 13
            font.bold: true
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }
}
