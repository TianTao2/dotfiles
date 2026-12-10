import Quickshell
import Quickshell.Io
import QtQuick

Scope {
    id: service
    property var previousCpu: []
    property string cpu: "?"
    property string ram: "?"
    property string battery: "?"
    property string volume: "?"
    property string wifi: ""

    function parseStats(text) {
        const values = {}
        for (const line of text.trim().split("\n")) {
            const separator = line.indexOf("=")
            if (separator >= 0)
                values[line.slice(0, separator)] = line.slice(separator + 1)
        }

        const counters = (values.cpu || "").trim().split(/\s+/).map(Number)
        if (counters.length === 5 && counters.every(x => Number.isFinite(x))) {
            if (previousCpu.length === 5) {
                const delta = counters.map((x, i) => x - previousCpu[i])
                const total = delta.reduce((x, y) => x + y, 0)
                if (total > 0)
                    cpu = Math.round(100 * (total - delta[4]) / total) + "%"
            }
            previousCpu = counters
        }

        ram = percentage(values.ram)
        volume = percentage(values.volume)
        battery = values.battery && Number(values.battery) >= 0
            ? values.battery + "%" + (values.ac === "1" ? " +" : "")
            : "N/A"
        wifi = values.wifi || ""
    }

    function percentage(value) {
        return value && value !== "?" ? value + "%" : "?"
    }

    Process {
        id: sampler
        command: ["/bin/sh", Quickshell.shellDir + "/scripts/stats.sh"]
        stdout: StdioCollector {
            onStreamFinished: service.parseStats(text)
        }
    }

    Timer {
        interval: 2000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: if (!sampler.running) sampler.running = true
    }
}
