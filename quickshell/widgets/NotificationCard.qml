import Quickshell
import Quickshell.Services.Notifications
import QtQuick
import QtQuick.Layouts

Item {
    id: card
    required property var theme
    required property var notification
    readonly property bool critical: notification.urgency === NotificationUrgency.Critical
    readonly property real timeout: notification.expireTimeout
    implicitHeight: content.implicitHeight + 24
    height: implicitHeight
    clip: true

    HoverHandler { id: hover }

    Timer {
        id: expiry
        interval: card.timeout > 0 ? Math.max(1, Math.round(card.timeout * 1000)) : card.theme.notificationTimeout
        running: !card.critical && card.timeout !== 0 && !hover.hovered
        onTriggered: card.notification.expire()
    }

    Rectangle {
        id: surface
        width: parent.width
        height: parent.height
        radius: card.theme.radius
        color: card.theme.bg
        border.color: card.critical ? card.theme.workspaceActive : card.theme.border
        opacity: 0
        x: 24

        Component.onCompleted: reveal.start()
        ParallelAnimation {
            id: reveal
            NumberAnimation { target: surface; property: "x"; to: 0; duration: card.theme.revealDuration; easing.type: Easing.OutCubic }
            NumberAnimation { target: surface; property: "opacity"; to: 1; duration: card.theme.fadeDuration }
        }

        ColumnLayout {
            id: content
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 12
            spacing: 7

            RowLayout {
                Layout.fillWidth: true
                Image {
                    readonly property string iconName: card.notification.appIcon || ""
                    source: iconName.startsWith("/") ? "file://" + iconName
                        : iconName.includes("://") ? iconName
                        : iconName ? Quickshell.iconPath(iconName, true) : ""
                    visible: status === Image.Ready
                    Layout.preferredWidth: 18
                    Layout.preferredHeight: 18
                    fillMode: Image.PreserveAspectFit
                }
                Text {
                    Layout.fillWidth: true
                    text: card.notification.appName || "Notification"
                    textFormat: Text.PlainText
                    color: card.critical ? card.theme.workspaceActive : card.theme.muted
                    font.family: card.theme.fontFamily
                    font.pixelSize: card.theme.fontSize
                    elide: Text.ElideRight
                }
                Rectangle {
                    Layout.preferredWidth: 24
                    Layout.preferredHeight: 24
                    radius: 12
                    color: closeMouse.containsMouse ? card.theme.card : "transparent"
                    Text {
                        anchors.centerIn: parent
                        text: "×"
                        color: card.theme.fg
                        font.pixelSize: 18
                    }
                    MouseArea {
                        id: closeMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: card.notification.dismiss()
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                visible: text.length > 0
                text: card.notification.summary
                textFormat: Text.PlainText
                color: card.theme.fg
                font.family: card.theme.fontFamily
                font.pixelSize: card.theme.fontSize + 2
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                visible: text.length > 0
                text: card.notification.body
                textFormat: Text.PlainText
                color: card.theme.fg
                font.family: card.theme.fontFamily
                font.pixelSize: card.theme.fontSize
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
            }

            Flow {
                Layout.fillWidth: true
                Layout.preferredHeight: implicitHeight
                spacing: 5
                visible: card.notification.actions.length > 0

                Repeater {
                    model: card.notification.actions
                    delegate: Rectangle {
                        required property var modelData
                        width: Math.min(content.width, actionLabel.implicitWidth + 18)
                        height: 20
                        radius: 6
                        color: actionMouse.containsMouse ? card.theme.border : card.theme.card
                        Text {
                            id: actionLabel
                            anchors.fill: parent
                            anchors.margins: 5
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: modelData.text || "Open"
                            textFormat: Text.PlainText
                            color: card.theme.fg
                            font.family: card.theme.fontFamily
                            font.pixelSize: card.theme.fontSize
                            elide: Text.ElideRight
                        }
                        MouseArea {
                            id: actionMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: modelData.invoke()
                        }
                    }
                }
            }
        }
    }
}
