import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

PopupWindow {
    id: popup

    required property var theme
    required property var dock
    required property string control
    property real targetX: 0
    readonly property bool brightness: control === "brightness"
    property int level: -1
    property int pendingLevel: -1
    property string errorMessage: ""

    anchor.window: dock
    anchor.rect.x: Math.max(0, Math.min(dock.width - width, targetX - width / 2))
    anchor.rect.y: dock.height + theme.gap
    grabFocus: true
    visible: false
    color: "transparent"
    implicitWidth: 240
    implicitHeight: content.implicitHeight + 24

    function refresh() {
        if (!reader.running && !writer.running && pendingLevel < 0 && !levelSlider.pressed)
            reader.running = true
    }

    function queueLevel(value) {
        level = Math.round(value)
        pendingLevel = level
        errorMessage = ""
        debounce.restart()
    }

    function applyPending() {
        if (writer.running || reader.running || pendingLevel < 0)
            return
        const value = pendingLevel
        pendingLevel = -1
        writer.command = brightness
            ? ["backlight", String(value)]
            : ["mixer", "vol.volume=" + (value / 100).toFixed(2)]
        writer.running = true
    }

    onVisibleChanged: {
        if (visible) {
            refresh()
            reveal.restart()
        } else {
            reveal.stop()
        }
    }

    Process {
        id: reader
        command: popup.brightness ? ["backlight", "-q"] : ["mixer", "-o", "vol"]
        stdout: StdioCollector {
            id: readOutput
        }
        onExited: function(exitCode, exitStatus) {
            if (popup.pendingLevel >= 0 || levelSlider.pressed) {
                popup.applyPending()
                return
            }
            const raw = readOutput.text.trim()
            const match = popup.brightness
                ? raw.match(/^(\d+)%?$/)
                : raw.match(/vol\.volume\s*=\s*([0-9.]+)(?::([0-9.]+))?/)
            if (exitCode !== 0 || !match) {
                popup.level = -1
                popup.errorMessage = "Cannot read device level"
                return
            }
            const value = popup.brightness ? Number(match[1]) : 100 * Number(match[1])
            popup.level = Math.max(0, Math.min(100, Math.round(value)))
            popup.errorMessage = ""
        }
    }

    Process {
        id: writer
        onExited: function(exitCode, exitStatus) {
            if (exitCode !== 0) {
                popup.errorMessage = "Cannot set level (check permissions)"
                popup.pendingLevel = -1
                popup.level = -1
            } else if (popup.pendingLevel >= 0) {
                debounce.restart()
            } else if ((popup.visible || popup.brightness) && !levelSlider.pressed) {
                popup.refresh()
            }
        }
    }

    Timer {
        id: debounce
        interval: 70
        onTriggered: popup.applyPending()
    }

    Timer {
        interval: 1500
        repeat: true
        running: popup.brightness || popup.visible
        triggeredOnStart: true
        onTriggered: popup.refresh()
    }

    Item {
        anchors.fill: parent
        clip: true

        Rectangle {
            id: surface
            width: parent.width
            height: parent.height
            radius: theme.radius
            color: theme.bg
            border.color: theme.border

            ParallelAnimation {
                id: reveal
                NumberAnimation {
                    target: surface
                    property: "y"
                    from: -20
                    to: 0
                    duration: theme.revealDuration
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: surface
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: theme.fadeDuration
                }
            }

            ColumnLayout {
                id: content
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: popup.brightness ? "Brightness" : "Volume"
                        color: theme.fg
                        font.family: theme.fontFamily
                        font.pixelSize: theme.fontSize
                        Layout.fillWidth: true
                    }
                    Text {
                        text: popup.level < 0 ? "—" : popup.level + "%"
                        color: theme.accent
                        font.family: theme.fontFamily
                        font.pixelSize: theme.fontSize
                    }
                }

                Slider {
                    id: levelSlider
                    Layout.fillWidth: true
                    implicitHeight: 24
                    from: popup.brightness ? 1 : 0
                    to: 100
                    stepSize: 1
                    value: Math.max(from, popup.level)
                    enabled: popup.level >= 0
                    onMoved: popup.queueLevel(value)
                    onPressedChanged: if (!pressed && popup.pendingLevel >= 0) popup.applyPending()

                    background: Rectangle {
                        x: levelSlider.leftPadding
                        y: levelSlider.topPadding + (levelSlider.availableHeight - height) / 2
                        width: levelSlider.availableWidth
                        height: 5
                        radius: 3
                        color: theme.border
                        Rectangle {
                            width: levelSlider.visualPosition * parent.width
                            height: parent.height
                            radius: parent.radius
                            color: theme.accent
                        }
                    }
                    handle: Rectangle {
                        x: levelSlider.leftPadding + levelSlider.visualPosition * (levelSlider.availableWidth - width)
                        y: levelSlider.topPadding + (levelSlider.availableHeight - height) / 2
                        width: 13
                        height: 13
                        radius: 7
                        color: theme.fg
                    }
                }

                Text {
                    Layout.fillWidth: true
                    wrapMode: Text.Wrap
                    text: popup.errorMessage || (popup.brightness ? "Display backlight" : "Default audio output")
                    color: theme.muted
                    font.family: theme.fontFamily
                    font.pixelSize: 10
                }
            }
        }
    }
}
