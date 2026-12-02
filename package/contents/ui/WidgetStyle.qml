import QtQuick
import org.kde.kirigami as Kirigami

Item {
    id: root

    property bool glass: true
    property int glassTransparency: 30
    readonly property real surfaceOpacity: Math.max(0, Math.min(1, (100 - root.glassTransparency) / 100))

    function withAlpha(value, opacity) {
        return Qt.rgba(value.r, value.g, value.b, opacity)
    }

    readonly property int cardRadius: root.glass ? 14 : 10
    readonly property int noteRadius: root.glass ? 11 : 9
    readonly property int popupRadius: root.glass ? 12 : 8
    readonly property int stripeInset: root.glass ? 5 : 0
    readonly property int stripeRadius: root.glass ? 2 : 0

    readonly property color accent: root.glass ? Kirigami.Theme.highlightColor : "#00d4ff"
    readonly property color text: root.glass ? Kirigami.Theme.textColor : "#e5e7eb"
    readonly property color strongText: root.glass ? Kirigami.Theme.textColor : "#ffffff"
    readonly property color secondaryText: root.glass ? Kirigami.Theme.disabledTextColor : "#8b93a1"
    readonly property color mutedAccent: root.glass ? Kirigami.Theme.disabledTextColor : "#4b5563"

    readonly property color widgetBackground: root.glass ? "transparent" : "#0e1116"
    readonly property color widgetBorder: root.glass ? "transparent" : "#1b2430"
    readonly property color compactBackground: root.glass
                                               ? root.withAlpha(Kirigami.Theme.backgroundColor, 0.68 * root.surfaceOpacity)
                                               : "#0e1116"
    readonly property color compactBorder: root.glass
                                           ? root.withAlpha(Kirigami.Theme.textColor, 0.22)
                                           : "#1b2430"

    readonly property color cardBackground: root.glass
                                            ? root.withAlpha(Kirigami.Theme.alternateBackgroundColor, 0.42 * root.surfaceOpacity)
                                            : "#131a24"
    readonly property color activeCardBackground: root.glass
                                                  ? root.withAlpha(Kirigami.Theme.highlightColor, 0.20 * root.surfaceOpacity)
                                                  : "#17202c"
    readonly property color cardBorder: root.glass
                                        ? root.withAlpha(Kirigami.Theme.textColor, 0.16)
                                        : "#1b2430"
    readonly property color noteBackground: root.glass
                                            ? root.withAlpha(Kirigami.Theme.backgroundColor, 0.48 * root.surfaceOpacity)
                                            : "#171e2a"

    readonly property color separator: root.glass
                                       ? root.withAlpha(Kirigami.Theme.textColor, 0.16)
                                       : "#1b2430"
    readonly property color popupBackground: root.glass
                                             ? root.withAlpha(Kirigami.Theme.backgroundColor, 0.96)
                                             : "#151b24"
    readonly property color popupBorder: root.glass
                                         ? root.withAlpha(Kirigami.Theme.textColor, 0.22)
                                         : "#2a3442"
    readonly property color popupSelected: root.glass
                                           ? root.withAlpha(Kirigami.Theme.highlightColor, 0.24)
                                           : "#1d2b39"
    readonly property color popupHover: root.glass
                                        ? root.withAlpha(Kirigami.Theme.textColor, 0.08)
                                        : "#1a222d"

    readonly property color sliderTrack: root.glass
                                         ? root.withAlpha(Kirigami.Theme.textColor, 0.18)
                                         : "#1e2730"
    readonly property color knobBorder: root.glass
                                        ? root.withAlpha(Kirigami.Theme.backgroundColor, 0.95)
                                        : "#0e1116"
}
