import Quickshell
import QtQuick
import QtQuick.Layouts
import "../components"

PanelWindow {
    id: centerDock

    required property var theme
    required property var weatherService
    required property date now
    signal opening()
    function closePopup() {
        calendarPopup.visible = false
    }

    anchors.top: true

    implicitWidth: clock.implicitWidth + 32
    implicitHeight: theme.dockHeight
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    DockShape {
        anchors.fill: parent
        fillColor: theme.bg
        strokeColor: theme.border
        curve: theme.radius
        Chip {
            theme: centerDock.theme
            id: clock
            anchors.centerIn: parent
            label: Qt.formatDateTime(centerDock.now, theme.dateFormat)
            onClicked: {
                if (!calendarPopup.visible) {
                    centerDock.opening()
                    calendarPopup.monthOffset = 0
                }
                calendarPopup.visible = !calendarPopup.visible
            }
        }
    }
    CalendarPopup {
        id: calendarPopup
        theme: centerDock.theme
        dock: centerDock
        weatherService: centerDock.weatherService
        now: centerDock.now
    }
}
