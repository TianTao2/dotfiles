import Quickshell
import QtQuick
import QtQuick.Layouts
import "../components"

PanelWindow {
    id: workspaceDock
    required property var theme
    required property var niri
    required property var stats
    readonly property var localWorkspaces: niri.workspaces.filter(w => screen && w.output === screen.name).sort((a, b) => a.idx - b.idx)

    anchors {
        top: true
        left: true
    }

    margins {
        top: theme.gap
        left: theme.gap
    }

    implicitWidth: Math.max(40, workspaceRow.implicitWidth+22)
    implicitHeight: theme.dockHeight
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore

    Rectangle {
        anchors.fill: parent
        radius: theme.radius
        color: theme.bg
        border.color: theme.border
        Row {
            id: workspaceRow
            anchors.centerIn: parent
            spacing: 3
            Repeater {
                model: localWorkspaces
                Item {
                    id: workspace
                    required property var modelData
                    readonly property bool active: modelData.is_active
                    readonly property string name: modelData.name || String(modelData.idx)

                    width: Math.max(28, workspaceLabel.implicitWidth + 8)
                    height: 28

                    Rectangle {
                        anchors.centerIn: parent
                        width: workspaceDock.theme.workspaceDiameter
                        height: width
                        radius: width / 2
                        color: "transparent"
                        Behavior on color {
                            ColorAnimation { duration: workspaceDock.theme.hoverDuration }
                        }
                    }

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 1

                        width: theme.workspaceUnderlineWidth
                        height: theme.workspaceUnderlineHeight
                        radius: height / 2

                        color: theme.workspaceActive
                        opacity: modelData.is_focused ? 1 : 0

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 120
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    Text {
                        id: workspaceLabel
                        anchors.centerIn: parent
                        text: workspace.name
                        color: workspaceDock.theme.fg
                        font.family: workspaceDock.theme.chipFontFamily
                        font.pixelSize: workspaceDock.theme.chipFontSize
                    }

                    MouseArea {
                        id: workspaceMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: workspaceDock.niri.focusWorkspace(workspace.modelData)
                    }
                }
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter

                text: " | "
                color: theme.muted

                font.family: theme.fontFamily
                font.pixelSize: theme.fontSize
            }

            Row {
                id: wifiModule

                anchors.verticalCenter: parent.verticalCenter
                spacing: 5

                StatusIcon {
                    anchors.verticalCenter: parent.verticalCenter

                    kind: "wifi"
                    value: workspaceDock.stats.wifi
                    tint: theme.fg

                    width: 22
                    height: 22
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter

                    visible: workspaceDock.stats.wifi !== ""
                    text: workspaceDock.stats.wifi
                    textFormat: Text.PlainText

                    color: theme.fg
                    font.family: theme.fontFamily
                    font.pixelSize: theme.fontSize
                }
            }
        }
    }
}
