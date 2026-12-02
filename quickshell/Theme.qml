import QtQuick

QtObject {
    readonly property color bg: "#101216"
    readonly property color fg: "#dce1ea"
    readonly property color muted: "#9299a7"
    readonly property color accent: "#a8b8d5"
    readonly property color border: "#303642"
    readonly property color card: "#232730"
    readonly property string fontFamily: "Terminess Nerd Font Mono"
    readonly property int fontSize: 16
    readonly property string chipFontFamily: "Terminess Nerd Font Mono"
    readonly property int chipFontSize: 16
    readonly property int gap: 3
    readonly property int dockHeight: 36
    readonly property int radius: 10
    readonly property int calendarPadding: 16
    readonly property int calendarWidth: 400
    readonly property int revealDuration: 210
    readonly property int fadeDuration: 180
    readonly property int monthDuration: 230
    readonly property int hoverDuration: 120
    readonly property string dateFormat: "ddd, dd MMM  ·  HH:mm"
}
