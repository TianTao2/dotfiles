import QtQuick
import QtQuick.Layouts

GridLayout {
    id: grid
    required property date month
    required property date todayDate
    property color fg: "#dce1ea"
    property color muted: "#9299a7"
    property color accent: "#a8b8d5"
    property color bg: "#101216"
    property string fontFamily: "Terminess Nerd Font Mono"
    property int fontSize: 16
    columns: 7
    rowSpacing: 3
    columnSpacing: 3
    Repeater {
        model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
        Text {
            required property string modelData
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: modelData
            color: grid.muted
            font.family: grid.fontFamily
            font.pixelSize: grid.fontSize
        }
    }
    Repeater {
        model: 42
        Rectangle {
            id: dayCell
            required property int index
            property date dayDate: new Date(grid.month.getFullYear(), grid.month.getMonth(), 1+index-(grid.month.getDay()+6)%7)
            property bool today: dayDate.toDateString() === grid.todayDate.toDateString()
            Layout.fillWidth: true
            implicitHeight: 27
            radius: 6
            color: today ? grid.accent : "transparent"
            Text {
                anchors.centerIn: parent
                text: dayCell.dayDate.getDate()
                color: dayCell.today ? grid.bg : dayCell.dayDate.getMonth() === grid.month.getMonth() ? grid.fg : grid.muted
                opacity: dayCell.dayDate.getMonth() === grid.month.getMonth() ? 1 : 0.45
                font.family: grid.fontFamily
                font.pixelSize: grid.fontSize
            }
        }
    }
}
