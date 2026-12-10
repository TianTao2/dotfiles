import QtQuick

QtObject {
    readonly property color bg: "#000000"
    readonly property color fg: "#dce1ea"

    readonly property color muted: "#9299a7"

    readonly property color workspaceActive: "#ed984e"
    readonly property int workspaceUnderlineWidth: 14
    readonly property int workspaceUnderlineHeight: 3

    readonly property int notificationWidth: 340
    readonly property int notificationTimeout: 5000
    readonly property int notificationLimit: 4

    readonly property color accent: "#a8b8d5"
    readonly property color border: "#000000"

    readonly property color card: "#111111"

    readonly property string fontFamily: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 14
    readonly property string chipFontFamily: "JetBrainsMono Nerd Font"
    readonly property int chipFontSize: 14

    readonly property int gap: 3
    readonly property int dockHeight: 36
    readonly property int radius: 10

    readonly property int calendarPadding: 20
    readonly property int calendarWidth: 540
    readonly property string dateFormat: "ddd, dd MMM · HH:mm"

    readonly property int revealDuration: 210
    readonly property int fadeDuration: 180

    readonly property int monthDuration: 230
    readonly property int hoverDuration: 120
}
