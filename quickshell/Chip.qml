import "."
import QtQuick

Rectangle {
    id: root

    property string label: ""
    property string iconKind: ""
    property bool selected: false

    signal clicked()

    implicitWidth: content.implicitWidth + 18
    implicitHeight: 28
    radius: 7

    color: selected ? "#a8b8d5" : mouse.containsMouse ? "#303642" : "transparent"
    Behavior on color { ColorAnimation { duration: 120 } }

    Row {
        id: content

        anchors.centerIn: parent
        spacing: 7

        StatusIcon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.iconKind !== ""
            kind: root.iconKind; tint: root.selected ? "#101216" : "#dce1ea"
        }
        Text {
            id: caption
            anchors.verticalCenter: parent.verticalCenter
            visible: root.label !== ""
            text: root.label
            color: root.selected ? "#101216" : "#dce1ea"
            font.family: "monospace"
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
    }
    MouseArea { id: mouse; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}
