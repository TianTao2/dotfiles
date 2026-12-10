import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: stack
    required property var theme
    required property var notifications

    anchors {
        top: true
        right: true
    }
    margins {
        top: theme.dockHeight + 2 * theme.gap
        right: theme.gap
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    color: "transparent"
    visible: screen !== null && cards.count > 0
    implicitWidth: Math.min(theme.notificationWidth, screen ? screen.width : theme.notificationWidth)
    implicitHeight: Math.max(1, list.implicitHeight)

    Column {
        id: list
        width: parent.width
        spacing: stack.theme.gap

        Repeater {
            id: cards
            model: stack.notifications
            delegate: NotificationCard {
                required property var modelData
                width: list.width
                theme: stack.theme
                notification: modelData
            }
        }
    }
}
