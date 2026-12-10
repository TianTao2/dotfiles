import Quickshell
import QtQuick
import QtQuick.Layouts
import "../components"
import Quickshell.Services.SystemTray

PanelWindow {
    id: trayDock

    required property var theme
    required property real statusWidth

    anchors {
        top: true
        right: true
    }

    margins {
        top: theme.gap
        right: statusWidth + 2 * theme.gap
    }

    visible: SystemTray.items.values.length > 0

    implicitHeight: theme.dockHeight
    implicitWidth: trayRow.implicitWidth + 20

    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    Rectangle {
        anchors.fill: parent
        radius: theme.radius
        color: theme.bg
        border.color: theme.border

        Row {
            id: trayRow

            anchors.centerIn: parent
            spacing: 8

            Repeater {
                model: SystemTray.items

                delegate: Item {
                    id: trayItem

                    required property var modelData

                    width: 22
                    height: 26

                    Rectangle {
                        anchors.fill: parent
                        radius: 5

                        color: trayMouse.containsMouse
                            ? theme.border
                            : "transparent"

                        Behavior on color {
                            ColorAnimation {
                                duration: theme.hoverDuration
                            }
                        }
                    }

                    Image {
                        anchors.centerIn: parent

                        width: 18
                        height: 18

                        source: trayItem.modelData.icon

                        sourceSize.width: 18
                        sourceSize.height: 18

                        fillMode: Image.PreserveAspectFit
                        smooth: true
                    }

                    QsMenuAnchor {
                        id: trayMenu

                        menu: trayItem.modelData.menu
                        anchor.window: trayDock

                        anchor.rect.x: trayRow.x + trayItem.x
                        anchor.rect.y: trayDock.height
                    }

                    MouseArea {
                        id: trayMouse

                        anchors.fill: parent
                        hoverEnabled: true

                        cursorShape: Qt.PointingHandCursor

                        acceptedButtons: Qt.LeftButton
                            | Qt.RightButton
                            | Qt.MiddleButton

                        onClicked: function(mouse) {
                            if (mouse.button === Qt.MiddleButton) {
                                trayItem.modelData.secondaryActivate()
                            } else if (trayItem.modelData.hasMenu) {
                                trayMenu.open()
                            } else {
                                trayItem.modelData.activate()
                            }
                        }

                        onWheel: function(wheel) {
                            trayItem.modelData.scroll(
                                wheel.angleDelta.y !== 0
                                    ? wheel.angleDelta.y
                                    : wheel.angleDelta.x,
                                wheel.angleDelta.y === 0
                            )
                        }
                    }
                }
            }
        }
    }
}
