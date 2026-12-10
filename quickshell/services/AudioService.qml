import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import QtQuick

Scope {
    id: service

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var sinks: Pipewire.nodes.values.filter(node =>
        node.audio && node.isSink && !node.isStream)
    readonly property var sources: Pipewire.nodes.values.filter(node =>
        node.audio && !node.isSink && !node.isStream)
    readonly property var streams: Pipewire.nodes.values.filter(node =>
        node.audio && !node.isSink && node.isStream)
    readonly property bool available: Pipewire.ready && sink !== null && sink !== undefined && sink.ready
    property int ossVolume: -1
    property bool ossMuted: false
    property string ossDevice: ""
    property string ossError: ""
    property int pendingVolume: -1
    readonly property string volumeLabel: ossVolume < 0 ? "?"
        : (ossMuted ? "0%" : ossVolume + "%")

    function refreshOss() {
        if (!ossRead.running && !ossWrite.running && pendingVolume < 0)
            ossRead.running = true
    }

    function setOssVolume(value) {
        pendingVolume = Math.max(0, Math.min(100, Math.round(value)))
        ossVolume = pendingVolume
        writeDelay.restart()
    }

    function toggleOssMute() {
        if (ossWrite.running || pendingVolume >= 0) return
        ossWrite.command = ["/usr/sbin/mixer", "vol.mute=toggle"]
        ossWrite.running = true
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: service.refreshOss()
    }

    Timer {
        id: writeDelay
        interval: 100
        onTriggered: {
            if (ossWrite.running || ossRead.running) {
                restart()
                return
            }
            if (service.pendingVolume < 0) return
            ossWrite.command = ["/usr/sbin/mixer", "vol.volume=" + service.pendingVolume + "%"]
            service.pendingVolume = -1
            ossWrite.running = true
        }
    }

    Process {
        id: ossRead
        command: ["/bin/sh", "-c", "printf 'device='; /sbin/sysctl -n hw.snd.default_unit; /usr/sbin/mixer -o vol"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (service.pendingVolume >= 0 || ossWrite.running) return
                const volume = text.match(/vol\.volume=([0-9.]+)(?::([0-9.]+))?/)
                const mute = text.match(/vol\.mute=(on|off|1|0)/)
                const device = text.match(/device=(\d+)/)
                service.ossVolume = volume ? Math.round(100 * Math.max(Number(volume[1]), Number(volume[2] || volume[1]))) : -1
                service.ossMuted = mute ? (mute[1] === "on" || mute[1] === "1") : false
                service.ossDevice = device ? "pcm" + device[1] : "default device"
            }
        }
    }

    Process {
        id: ossWrite
        onExited: function(exitCode, exitStatus) {
            service.ossError = exitCode === 0 ? "" : "OSS mixer command failed"
            service.refreshOss()
        }
    }

    PwObjectTracker {
        objects: service.sinks.concat(service.sources, service.streams)
    }

    function selectSink(node) {
        Pipewire.preferredDefaultAudioSink = node
    }

    function selectSource(node) {
        Pipewire.preferredDefaultAudioSource = node
    }

    function deviceName(node) {
        return node ? (node.description || node.name || "Unknown device") : "No device"
    }
}
