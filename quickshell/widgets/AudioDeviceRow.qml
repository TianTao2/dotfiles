import QtQuick
import QtQuick.Layouts

Rectangle {
    id: device
    required property var theme
    required property var node
    required property bool selected
    signal chosen()
    implicitHeight: details.implicitHeight + 14
    radius: 6
    color: selected || hit.containsMouse ? theme.card : "transparent"
    border.color: selected ? theme.accent : theme.border

    RowLayout {
        anchors.fill: parent
        anchors.margins: 7
        spacing: 8
        Text {
            text: device.selected ? "●" : "○"
            color: device.theme.accent
        }
        ColumnLayout {
            id: details
            Layout.fillWidth: true
            spacing: 2
            Text {
                Layout.fillWidth: true
                text: device.node.description || device.node.name
                wrapMode: Text.Wrap
                color: device.theme.fg
                font.family: device.theme.fontFamily
                font.pixelSize: device.theme.fontSize
            }
            Text {
                Layout.fillWidth: true
                text: device.node.name
                elide: Text.ElideRight
                color: device.theme.muted
                font.family: device.theme.fontFamily
                font.pixelSize: 10
            }
        }
    }
    MouseArea {
        id: hit
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: device.chosen()
    }
}
