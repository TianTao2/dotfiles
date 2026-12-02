import Quickshell
import QtQuick
import QtQuick.Layouts
import "../components"

PanelWindow {
    id: statusDock

    required property var theme
    required property var stats
    required property var audio
    signal opening()
    function closePopup() {
        powerPopup.visible = false
        brightnessPopup.visible = false
        volumePopup.visible = false
    }

    function togglePopup(popup, item) {
        const wasVisible = popup.visible
        closePopup()
        if (!wasVisible) {
            opening()
            if (item) popup.targetX = statusRow.x + item.x + item.width / 2
            popup.visible = true
        }
    }

    anchors {
        top: true
        right: true
    }

    margins {
        top: theme.gap
        right: theme.gap
    }

    implicitWidth: statusRow.implicitWidth+22
    implicitHeight: theme.dockHeight
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    Rectangle {
        anchors.fill: parent
        radius: theme.radius
        color: theme.bg
        border.color: theme.border
        RowLayout {
            id: statusRow
            anchors.centerIn: parent
            spacing: 12
            Repeater {
                model: ["cpu", "ram", "volume", "wifi", "battery"]
                Item {
                    id: indicator
                    required property string modelData
                    readonly property string reading: modelData === "volume"
                        ? statusDock.audio.volumeLabel : statusDock.stats[modelData]
                    implicitWidth: indicatorContent.implicitWidth
                    implicitHeight: indicatorContent.implicitHeight
                    Layout.alignment: Qt.AlignVCenter

                    Row {
                        id: indicatorContent
                        anchors.centerIn: parent
                        spacing: 4

                        StatusIcon {
                            anchors.verticalCenter: parent.verticalCenter
                            kind: indicator.modelData
                            value: indicator.reading
                            tint: theme.fg
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: indicator.modelData !== "wifi" || indicator.reading !== ""
                            text: indicator.reading
                            textFormat: Text.PlainText
                            color: theme.fg
                            font.family: theme.fontFamily
                            font.pixelSize: theme.fontSize
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: indicator.modelData === "volume" || indicator.modelData === "battery"
                        cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: statusDock.togglePopup(
                            indicator.modelData === "volume" ? volumePopup : brightnessPopup,
                            indicator
                        )
                    }
                }
            }
            Chip {
                theme: statusDock.theme
                iconKind: "power"
                selected: powerPopup.visible
                onClicked: statusDock.togglePopup(powerPopup, null)
            }
        }
    }

    AudioPopup {
        id: volumePopup
        theme: statusDock.theme
        dock: statusDock
        audio: statusDock.audio
    }

    LevelPopup {
        id: brightnessPopup
        theme: statusDock.theme
        dock: statusDock
        control: "brightness"
    }

    PowerMenu {
        id: powerPopup
        theme: statusDock.theme
        dock: statusDock
    }
}
