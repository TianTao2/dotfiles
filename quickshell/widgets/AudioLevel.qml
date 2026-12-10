import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

RowLayout {
    id: control
    required property var theme
    required property var node
    readonly property bool available: node !== null && node !== undefined && node.ready && node.audio !== null
    spacing: 8

    Button {
        text: control.available && control.node.audio.muted ? "Unmute" : "Mute"
        enabled: control.available
        font.family: control.theme.fontFamily
        font.pixelSize: 10
        onClicked: control.node.audio.muted = !control.node.audio.muted
        background: Rectangle {
            radius: 5
            color: parent.hovered ? control.theme.border : control.theme.card
        }
        contentItem: Text {
            text: parent.text
            font: parent.font
            color: control.theme.fg
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    Slider {
        id: level
        Layout.fillWidth: true
        implicitHeight: 24
        from: 0
        to: 100
        stepSize: 1
        enabled: control.available
        value: control.available ? control.node.audio.volume * 100 : 0
        onMoved: if (control.available) control.node.audio.volume = value / 100
        background: Rectangle {
            x: level.leftPadding
            y: level.topPadding + (level.availableHeight - height) / 2
            width: level.availableWidth
            height: 5
            radius: 3
            color: control.theme.border
            Rectangle {
                width: level.visualPosition * parent.width
                height: parent.height
                radius: 3
                color: control.theme.accent
            }
        }
        handle: Rectangle {
            x: level.leftPadding + level.visualPosition * (level.availableWidth - width)
            y: level.topPadding + (level.availableHeight - height) / 2
            width: 13
            height: 13
            radius: 7
            color: control.theme.fg
        }
    }

    Text {
        text: control.available ? Math.round(control.node.audio.volume * 100) + "%" : "—"
        color: control.theme.accent
        font.family: control.theme.fontFamily
        font.pixelSize: control.theme.fontSize
    }
}
