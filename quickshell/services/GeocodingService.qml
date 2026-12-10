import Quickshell
import Quickshell.Io
import QtQuick

Scope {
    id: service
    property string query: ""
    property var results: []
    property string error: ""
    readonly property bool busy: debounce.running || request.running
    property string requestedQuery: ""

    onQueryChanged: {
        results = []
        error = ""
        debounce.restart()
    }

    Timer {
        id: debounce
        interval: 400
        onTriggered: service.search()
    }

    function search() {
        if (request.running || query.trim().length < 2)
            return
        requestedQuery = query.trim()
        request.command = ["/usr/local/bin/curl", "-fsS", "--max-time", "10",
            "https://geocoding-api.open-meteo.com/v1/search?count=5&language=en&name="
            + encodeURIComponent(requestedQuery)]
        request.running = true
    }

    Process {
        id: request
        stdout: StdioCollector { id: response }
        onExited: function(exitCode, exitStatus) {
            if (service.requestedQuery !== service.query.trim()) {
                debounce.restart()
                return
            }
            try {
                if (exitCode !== 0) throw Error("Search request failed")
                const data = JSON.parse(response.text)
                service.results = data.results || []
            } catch (e) {
                service.error = "City search unavailable. Try again."
            }
        }
    }
}
