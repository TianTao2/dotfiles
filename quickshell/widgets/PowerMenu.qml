import Quickshell
import QtQuick
import QtQuick.Layouts
import "../components"

PopupWindow {
    id: powerPopup
    required property var theme
    required property var dock

    anchor.window: dock
    anchor.rect.x: dock.width - width
    anchor.rect.y: dock.height

    grabFocus: true
    visible: false

    implicitWidth: 170
    implicitHeight: powerColumn.implicitHeight + 12
    color: "transparent"

    onVisibleChanged: {
        if (visible) powerPopupReveal.restart()
        else powerPopupReveal.stop()
    }

    Item {
        anchors.fill: parent
        clip: true
        Rectangle {
            id: powerPopupSurface
            width: parent.width
            height: parent.height
            color: theme.bg
            radius: theme.radius
            border.color: theme.border
            ParallelAnimation {
                id: powerPopupReveal
                NumberAnimation {
                    target: powerPopupSurface
                    property: "y"
                    from: -28
                    to: 0
                    duration: theme.revealDuration
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: powerPopupSurface
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: theme.fadeDuration
                    easing.type: Easing.OutCubic
                }
            }
            ColumnLayout {
                id: powerColumn
                anchors.fill: parent
                anchors.margins: 6
                spacing: 4

                Chip {
                    theme: powerPopup.theme
                    Layout.fillWidth: true
                    iconKind: "logout"
                    label: "Log out"
                    onClicked: {
                        powerPopup.visible=false
                        Quickshell.execDetached(["niri","msg","action","quit"])
                    }
                }
                Chip {
                    theme: powerPopup.theme
                    Layout.fillWidth: true
                    iconKind: "reboot"
                    label: "Reboot"
                    onClicked: {
                        powerPopup.visible=false
                        Quickshell.execDetached(["/sbin/shutdown","-r","now"])
                    }
                }
                Chip {
                    theme: powerPopup.theme
                    Layout.fillWidth: true
                    iconKind: "power"
                    label: "Shutdown"
                    onClicked: {
                        powerPopup.visible=false
                        Quickshell.execDetached(["/sbin/shutdown","-p","now"])
                    }
                }
            }
        }
    }
}
