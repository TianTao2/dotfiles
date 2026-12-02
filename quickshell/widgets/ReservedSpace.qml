import Quickshell
import QtQuick
import QtQuick.Layouts
import "../components"

PanelWindow {
    required property var theme

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: theme.dockHeight + theme.gap
    exclusiveZone: theme.dockHeight + theme.gap
    color: "transparent"
    mask: Region {}
}
