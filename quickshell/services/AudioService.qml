import Quickshell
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
    readonly property string volumeLabel: available
        ? (sink.audio.muted ? "0%" : Math.round(sink.audio.volume * 100) + "%") : "?"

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
