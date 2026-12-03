import Quickshell
import QtQuick
import QtQuick.Layouts
import "../components"

PanelWindow {
    id: calendarPopup
    required property var theme
    required property var dock
    required property var weatherService
    required property date now
    property int monthOffset: 0
    readonly property date month: new Date(now.getFullYear(), now.getMonth() + monthOffset, 1)

    screen: dock.screen

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusionMode: ExclusionMode.Ignore
    focusable: true

    visible: false

    color: "transparent"
    onVisibleChanged: {
        if (visible) calendarPopupReveal.restart()
        else {
            weatherForecast.closeSearch()
            calendarPopupReveal.stop()
            monthSlide.stop()
            currentMonthGrid.x = 0
        }
    }

    Item {
        anchors.fill: parent
        clip: true

        // Capture clicks outside the calendar on the entire output.
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: calendarPopup.visible = false
        }

        Rectangle {
            id: calendarPopupSurface

            anchors.horizontalCenter: parent.horizontalCenter
            width: theme.calendarWidth
            height: calendarColumn.implicitHeight + 2 * theme.calendarPadding
            y: theme.dockHeight
            z: 1

            color: theme.bg
            radius: theme.radius
            border.color: theme.border

            // Consume clicks on empty space inside the calendar.
            // Interactive content is stacked above this area.
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
            }

            ParallelAnimation {
                id: calendarPopupReveal

                NumberAnimation {
                    target: calendarPopupSurface
                    property: "y"
                    from: theme.dockHeight - 28
                    to: theme.dockHeight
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
                        fontFamily: theme.fontFamily
                        fontSize: theme.fontSize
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
                        fontFamily: theme.fontFamily
                        fontSize: theme.fontSize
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
                    id: weatherForecast
                    Layout.fillWidth: true
                    theme: calendarPopup.theme
                    service: calendarPopup.weatherService
                }
            }
        }
    }
}
