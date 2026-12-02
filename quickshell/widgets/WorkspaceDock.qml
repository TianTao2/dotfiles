import Quickshell
import QtQuick
import QtQuick.Layouts
import "../components"

PanelWindow {
    id: workspaceDock
    required property var theme
    required property var niri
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
                Chip {
                    theme: workspaceDock.theme
                    required property var modelData
                    label: modelData.name || String(modelData.idx)
                    selected: modelData.is_active
                    onClicked: niri.focusWorkspace(modelData)
                }
            }
        }
    }
}
