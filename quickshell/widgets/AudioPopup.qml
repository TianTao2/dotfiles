import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

PopupWindow {
    id: popup
    required property var theme
    required property var dock
    required property var audio
    property real targetX: 0

    anchor.window: dock
    anchor.rect.x: Math.max(0, Math.min(dock.width - width, targetX - width / 2))
    anchor.rect.y: dock.height + theme.gap
    grabFocus: true
    visible: false
    color: "transparent"
    implicitWidth: 400
    implicitHeight: Math.min(620, content.implicitHeight + 24)
    onVisibleChanged: if (visible) reveal.restart()

    component Heading: Text {
        color: popup.theme.muted
        font.family: popup.theme.fontFamily
        font.pixelSize: 10
        Layout.fillWidth: true
    }
    component Rule: Rectangle {
        Layout.fillWidth: true
        implicitHeight: 1
        color: popup.theme.border
    }

    Item {
        anchors.fill: parent
        clip: true
        Rectangle {
            id: surface
            width: parent.width
            height: parent.height
            radius: popup.theme.radius
            color: popup.theme.bg
            border.color: popup.theme.border

            ParallelAnimation {
                id: reveal
                NumberAnimation {
                    target: surface
                    property: "y"
                    from: -20
                    to: 0
                    duration: popup.theme.revealDuration
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: surface
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: popup.theme.fadeDuration
                }
            }

            ScrollView {
                id: scroll
                anchors.fill: parent
                anchors.margins: 12
                contentWidth: availableWidth
                contentHeight: content.implicitHeight
                clip: true
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                ColumnLayout {
                    id: content
                    width: scroll.availableWidth
                    spacing: 8

                    Heading { text: "MASTER VOLUME · OSS" }
                    Text {
                        Layout.fillWidth: true
                        text: "FreeBSD default output · " + popup.audio.ossDevice
                        color: popup.theme.fg
                        font.family: popup.theme.fontFamily
                        font.pixelSize: popup.theme.fontSize
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Button {
                            text: popup.audio.ossMuted ? "Unmute" : "Mute"
                            enabled: popup.audio.ossVolume >= 0
                            onClicked: popup.audio.toggleOssMute()
                        }
                        Slider {
                            Layout.fillWidth: true
                            from: 0
                            to: 100
                            stepSize: 1
                            enabled: popup.audio.ossVolume >= 0
                            value: Math.max(0, popup.audio.ossVolume)
                            onMoved: popup.audio.setOssVolume(value)
                        }
                        Text {
                            text: popup.audio.ossVolume < 0 ? "—" : popup.audio.ossVolume + "%"
                            color: popup.theme.accent
                            font.family: popup.theme.fontFamily
                            font.pixelSize: popup.theme.fontSize
                        }
                    }
                    Text {
                        Layout.fillWidth: true
                        visible: popup.audio.ossError !== ""
                        text: popup.audio.ossError
                        color: popup.theme.fg
                        wrapMode: Text.Wrap
                    }
                    Rule {}
                    Heading { text: "SOFTWARE VOLUME · PIPEWIRE" }
                    Text {
                        Layout.fillWidth: true
                        text: popup.audio.deviceName(popup.audio.sink)
                        color: popup.theme.fg
                        font.family: popup.theme.fontFamily
                        font.pixelSize: popup.theme.fontSize + 1
                        wrapMode: Text.Wrap
                    }
                    AudioLevel {
                        Layout.fillWidth: true
                        theme: popup.theme
                        node: popup.audio.sink
                    }
                    Rule {}
                    Heading { text: "OUTPUT DEVICES · DEFAULT" }
                    Repeater {
                        model: popup.audio.sinks
                        AudioDeviceRow {
                            required property var modelData
                            Layout.fillWidth: true
                            theme: popup.theme
                            node: modelData
                            selected: node === popup.audio.sink
                            onChosen: popup.audio.selectSink(node)
                        }
                    }
                    Rule {}
                    Heading { text: "INPUT DEVICES · DEFAULT" }
                    Repeater {
                        model: popup.audio.sources
                        AudioDeviceRow {
                            required property var modelData
                            Layout.fillWidth: true
                            theme: popup.theme
                            node: modelData
                            selected: node === popup.audio.source
                            onChosen: popup.audio.selectSource(node)
                        }
                    }
                    AudioLevel {
                        Layout.fillWidth: true
                        visible: popup.audio.source !== null && popup.audio.source !== undefined
                        theme: popup.theme
                        node: popup.audio.source
                    }
                    Rule { visible: popup.audio.streams.length > 0 }
                    Heading { text: "APPLICATION VOLUMES"; visible: popup.audio.streams.length > 0 }
                    Repeater {
                        model: popup.audio.streams
                        ColumnLayout {
                            id: appRow
                            required property var modelData
                            Layout.fillWidth: true
                            Text {
                                Layout.fillWidth: true
                                text: popup.audio.deviceName(appRow.modelData)
                                color: popup.theme.fg
                                font.family: popup.theme.fontFamily
                                font.pixelSize: popup.theme.fontSize
                                elide: Text.ElideRight
                            }
                            AudioLevel {
                                Layout.fillWidth: true
                                theme: popup.theme
                                node: appRow.modelData
                            }
                        }
                    }
                    Button {
                        Layout.fillWidth: true
                        text: "Open Pavucontrol"
                        onClicked: {
                            Quickshell.execDetached(["pavucontrol"])
                            popup.visible = false
                        }
                    }
                }
            }
        }
    }
}
