import "."
import QtQuick

Rectangle {
    id: root

    required property var theme

    property string label: ""
    property string iconKind: ""
    property bool selected: false

    signal clicked()

    implicitWidth: content.implicitWidth + 18
    implicitHeight: 28
    radius: 7

    color: selected ? root.theme.accent : mouse.containsMouse ? root.theme.border : "transparent"
    Behavior on color { ColorAnimation { duration: root.theme.hoverDuration } }

    Row {
        id: content

        anchors.centerIn: parent
        spacing: 7

        StatusIcon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.iconKind !== ""
            kind: root.iconKind
            tint: root.selected ? root.theme.bg : root.theme.fg
        }
        Text {
            id: caption
            anchors.verticalCenter: parent.verticalCenter
            visible: root.label !== ""
            text: root.label
            color: root.selected ? root.theme.bg : root.theme.fg
            font.family: root.theme.chipFontFamily
            font.pixelSize: root.theme.chipFontSize
            verticalAlignment: Text.AlignVCenter
        }
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
