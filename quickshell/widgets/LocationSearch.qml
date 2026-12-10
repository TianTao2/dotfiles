import QtQuick
import QtQuick.Layouts
import "../services"

ColumnLayout {
    id: search
    required property var theme
    signal selected(var place)
    property int selectedIndex: 0
    spacing: 4

    function begin() {
        field.text = ""
        field.forceActiveFocus()
    }

    GeocodingService {
        id: geo
        query: field.text
        onResultsChanged: search.selectedIndex = 0
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 34
        radius: 6
        color: search.theme.card
        border.color: field.activeFocus ? search.theme.workspaceActive : search.theme.border
        TextInput {
            id: field
            anchors.fill: parent
            anchors.margins: 7
            color: search.theme.fg
            font.family: search.theme.fontFamily
            font.pixelSize: search.theme.fontSize

            focus: true
            activeFocusOnTab: true

            clip: true
            selectByMouse: true
            Keys.onDownPressed: search.selectedIndex = Math.max(0, Math.min(geo.results.length - 1, search.selectedIndex + 1))
            Keys.onUpPressed: search.selectedIndex = Math.max(0, search.selectedIndex - 1)
            Keys.onReturnPressed: if (geo.results[search.selectedIndex]) search.selected(geo.results[search.selectedIndex])
            Text {
                anchors.fill: parent
                visible: !field.text.length
                text: "Search for a city…"
                color: search.theme.muted
                font: field.font
            }
        }
    }

    Text {
        Layout.fillWidth: true
        visible: text !== ""
        text: geo.error || (geo.busy ? "Searching…" : field.text.trim().length >= 2 && !geo.results.length ? "No matching cities" : "")
        color: search.theme.muted
        font.family: search.theme.fontFamily
        font.pixelSize: search.theme.fontSize
        wrapMode: Text.Wrap
    }

    Repeater {
        model: geo.results
        Rectangle {
            id: result
            required property var modelData
            required property int index
            Layout.fillWidth: true
            implicitHeight: 48
            radius: 6
            color: mouse.containsMouse || index === search.selectedIndex ? search.theme.card : "transparent"
            border.color: index === search.selectedIndex ? search.theme.workspaceActive : "transparent"
            Column {
                anchors.fill: parent
                anchors.margins: 5
                Text {
                    width: parent.width
                    text: result.modelData.name
                    color: search.theme.fg
                    font.family: search.theme.fontFamily
                    font.pixelSize: search.theme.fontSize
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width
                    text: [result.modelData.admin1, result.modelData.country].filter(Boolean).join(", ")
                    color: search.theme.muted
                    font.family: search.theme.fontFamily
                    font.pixelSize: search.theme.fontSize
                    elide: Text.ElideRight
                }
            }
            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: search.selected(result.modelData)
            }
        }
    }
}
