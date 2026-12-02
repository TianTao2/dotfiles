import Quickshell
import QtQuick
import QtQuick.Layouts
import "../components"

PopupWindow {
    id: calendarPopup
    required property var theme
    required property var dock
    required property var weatherService
    required property date now
    property int monthOffset: 0
    readonly property date month: new Date(now.getFullYear(), now.getMonth() + monthOffset, 1)

    anchor.window: dock
    anchor.rect.x: (dock.width - width) / 2
    anchor.rect.y: dock.height

    grabFocus: true
    visible: false

    implicitWidth: theme.calendarWidth
    implicitHeight: calendarColumn.implicitHeight + 2 * theme.calendarPadding
    color: "transparent"
    onVisibleChanged: {
        if (visible) calendarPopupReveal.restart()
        else {
            calendarPopupReveal.stop()
            monthSlide.stop()
            currentMonthGrid.x = 0
        }
    }

    Item {
        anchors.fill: parent
        clip: true

        Rectangle {
            id: calendarPopupSurface

            width: parent.width
            height: parent.height

            color: theme.bg
            radius: theme.radius
            border.color: theme.border
            ParallelAnimation {
                id: calendarPopupReveal

                NumberAnimation {
                    target: calendarPopupSurface
                    property: "y"
                    from: -28
                    to: 0
                    duration: theme.revealDuration
                    easing.type: Easing.OutCubic
                }
                NumberAnimation {
                    target: calendarPopupSurface
                    property: "opacity"
                    from: 0
                    to: 1
                    duration: theme.fadeDuration
                    easing.type: Easing.OutCubic
                }
            }

            ColumnLayout {
                id: calendarColumn

                anchors.fill: parent
                anchors.margins: theme.calendarPadding
                spacing: 10

                Rectangle {

                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: theme.border

                }
                RowLayout {
                    Layout.fillWidth: true
                    Chip {
                        theme: calendarPopup.theme
                        label: "‹"
                        onClicked: monthViewport.shift(-1)
                    }
                    Text {
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        text: Qt.formatDate(calendarPopup.month,"MMMM yyyy")
                        color: theme.fg

                        font.family: theme.fontFamily
                        font.pixelSize: theme.fontSize
                    }
                    Chip {
                        theme: calendarPopup.theme
                        label: "›"
                        onClicked: monthViewport.shift(1)
                    }
                }

                Item {
                    id: monthViewport

                    Layout.fillWidth: true
                    implicitHeight: currentMonthGrid.implicitHeight
                    clip: true

                    property date oldMonth: calendarPopup.month
                    property int direction: 1

                    function shift(step) {
                        monthSlide.stop()
                        oldMonth = calendarPopup.month
                        direction = step
                        calendarPopup.monthOffset += step
                        monthSlide.restart()
                    }

                    MonthGrid {
                        id: oldMonthGrid
                        width: parent.width
                        month: monthViewport.oldMonth
                        todayDate: calendarPopup.now
                        visible: monthSlide.running
                        fg: theme.fg
                        muted: theme.muted
                        accent: theme.accent
                        bg: theme.bg
                    }

                    MonthGrid {
                        id: currentMonthGrid
                        width: parent.width
                        month: calendarPopup.month
                        todayDate: calendarPopup.now
                        fg: theme.fg
                        muted: theme.muted
                        accent: theme.accent
                        bg: theme.bg
                    }

                    ParallelAnimation {
                        id: monthSlide
                        NumberAnimation {
                            target: oldMonthGrid
                            property: "x"
                            from: 0
                            to: -monthViewport.direction * monthViewport.width
                            duration: theme.monthDuration
                            easing.type: Easing.OutCubic
                        }
                        NumberAnimation {
                            target: currentMonthGrid
                            property: "x"
                            from: monthViewport.direction * monthViewport.width
                            to: 0
                            duration: theme.monthDuration
                            easing.type: Easing.OutCubic
                        }
                    }
                }

                Rectangle {

                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: theme.border

                }
                WeatherForecast {
                    Layout.fillWidth: true
                    theme: calendarPopup.theme
                    service: calendarPopup.weatherService
                }
            }
        }
    }
}
