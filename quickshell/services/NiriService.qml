import Quickshell
import Quickshell.Io
import QtQuick

Scope {
    id: service
    property var workspaces: []

    function focusWorkspace(workspace) {
        Quickshell.execDetached(["niri", "msg", "action", "focus-workspace",
            String(workspace.name || workspace.idx)])
    }

    function workspaceEvent(line) {
        try {
            let event = JSON.parse(line)
            if (event.WorkspacesChanged) {
                workspaces = event.WorkspacesChanged.workspaces
            } else if (event.WorkspaceActivated) {
                let change = event.WorkspaceActivated
                let target = workspaces.find(w => w.id === change.id)

                if (!target) return

                workspaces = workspaces.map(w => {
                    let copy = Object.assign({}, w)
                    if (w.output === target.output) copy.is_active = w.id === change.id
                    if (change.focused) copy.is_focused = w.id === change.id
                    return copy
                })
            }
        } catch(e) {
            console.warn("Workspace IPC:", e)
        }
    }

    Process {
        id: eventStream
        command: ["niri", "msg", "--json", "event-stream"]
        running: true
        stdout: SplitParser {
            onRead: line => service.workspaceEvent(line)
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: if (!eventStream.running) eventStream.running = true
    }
}
