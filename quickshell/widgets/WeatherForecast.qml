import Quickshell
import QtQuick
import QtQuick.Layouts
import "../components"

ColumnLayout {
    id: forecast
    required property var theme
    required property var service
    spacing: 10

    property bool searchOpen: false
    function closeSearch() { searchOpen = false }

    RowLayout {
        Layout.fillWidth: true
        Text {
            Layout.fillWidth: true
            text: forecast.service.locationName + " / WEATHER"
            color: forecast.theme.muted
            font.family: forecast.theme.fontFamily
            font.pixelSize: forecast.theme.fontSize
            elide: Text.ElideRight
        }
        Chip {
            theme: forecast.theme
            label: forecast.searchOpen ? "Close" : "Search"
            onClicked: {
                forecast.searchOpen = !forecast.searchOpen
                if (forecast.searchOpen) locationSearch.begin()
            }
        }
    }

    LocationSearch {
        id: locationSearch
        Layout.fillWidth: true
        visible: forecast.searchOpen
        theme: forecast.theme
        onSelected: function(place) {
            forecast.service.selectLocation(place, true)
            forecast.closeSearch()
        }
    }

    Text {
        visible: !forecast.searchOpen
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: forecast.service.weather
            ? forecast.service.temperature(forecast.service.weather.current.temperature_2m)
                + "C  ·  " + forecast.service.condition(forecast.service.weather.current.weather_code)
            : forecast.service.weatherError
        color: forecast.theme.fg
        font.family: forecast.theme.fontFamily
        font.pixelSize: forecast.theme.fontSize
    }

    Text {
        visible: !forecast.searchOpen && forecast.service.weather !== null && forecast.service.weatherError !== ""
        text: forecast.service.weatherError + " (cached)"
        color: forecast.theme.muted
        font.family: forecast.theme.fontFamily
        font.pixelSize: forecast.theme.fontSize
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 4
        visible: !forecast.searchOpen && forecast.service.days.length > 0

        Repeater {
            model: forecast.service.days
            ForecastCard {
                required property var modelData
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 0
                Layout.preferredWidth: 1
                theme: forecast.theme
                service: forecast.service
                day: modelData
            }
        }
    }

    Text {
        text: "Forecast: Open-Meteo"
        color: forecast.theme.muted
        font.family: forecast.theme.fontFamily
        font.pixelSize: forecast.theme.fontSize
    }
}
