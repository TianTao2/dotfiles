import Quickshell
import QtQuick
import QtQuick.Layouts
import "../components"

Rectangle {
    id: card
    required property var theme
    required property var service
    required property var day

    implicitHeight: Math.max(110, content.implicitHeight + 16)
    radius: 7
    color: theme.card

    Column {
        id: content
        width: Math.max(0, parent.width - 8)
        anchors.centerIn: parent
        spacing: 5

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: Qt.formatDate(new Date(card.day.date + "T12:00:00"), "ddd")
            color: card.theme.muted
            font.family: card.theme.fontFamily
            font.pixelSize: card.theme.fontSize
        }

        StatusIcon {
            anchors.horizontalCenter: parent.horizontalCenter
            kind: "weather"
            value: String(card.day.code)
            width: 26
            height: 26
            tint: card.theme.fg
        }

        Text {
            width: parent.width
            height: font.pixelSize * 2.8
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            text: card.service.condition(card.day.code)
            color: card.theme.fg
            font.family: card.theme.fontFamily
            font.pixelSize: Math.min(11, card.theme.fontSize)
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: card.service.temperature(card.day.high) + " / " + card.service.temperature(card.day.low)
            color: card.theme.accent
            font.family: card.theme.fontFamily
            font.pixelSize: Math.min(11, card.theme.fontSize)
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 8
        }
    }
}
