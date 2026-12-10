import Quickshell
import Quickshell.Io
import QtQuick

Scope {
    id: service
    property string locationName: "Brno, Czechia"
    property real latitude: 49.1951
    property real longitude: 16.6068
    property string timezone: "Europe/Prague"
    property var weather: null
    property var days: []
    property string weatherError: "Loading forecast…"
    readonly property string weatherUrl: "https://api.open-meteo.com/v1/forecast?latitude="
        + latitude + "&longitude=" + longitude
        + "&current=temperature_2m,weather_code"
        + "&daily=weather_code,temperature_2m_max,temperature_2m_min"
        + "&timezone=" + encodeURIComponent(timezone) + "&forecast_days=6"

    property bool refreshPending: false
    property string requestedUrl: ""

    function selectLocation(place, persist) {
        if (!place || typeof place.name !== "string"
                || !Number.isFinite(place.latitude) || !Number.isFinite(place.longitude))
            return
        locationName = place.name + (place.country ? ", " + place.country : "")
        latitude = place.latitude
        longitude = place.longitude
        timezone = place.timezone || "auto"
        weather = null
        days = []
        weatherError = "Loading forecast…"
        if (persist) locationFile.setText(JSON.stringify(place))
        refreshPending = true
    }

    FileView {
        id: locationFile
        path: Qt.resolvedUrl("../weather-location.json")
        printErrors: false
        onLoaded: {
            try { service.selectLocation(JSON.parse(text()), false) }
            catch (e) { console.warn("Invalid saved weather location:", e) }
        }
    }

    function refresh() {
        if (forecast.running) { refreshPending = true; return }
        refreshPending = false
        requestedUrl = weatherUrl
        forecast.command = ["/usr/local/bin/curl", "-fsS", "--max-time", "15", requestedUrl]
        forecast.running = true
    }

    Timer {
        interval: 100
        repeat: true
        running: service.refreshPending && !forecast.running
        onTriggered: service.refresh()
    }

    function temperature(value) {
        return typeof value === "number" && Number.isFinite(value)
            ? Math.round(value) + "°" : "—"
    }

    function parseForecast(text) {
        const result = JSON.parse(text)
        if (!result.current || !result.daily || !Array.isArray(result.daily.time))
            throw Error("No forecast data")

        const daily = result.daily
        const nextDays = daily.time.slice(1, 6).map((date, offset) => {
            const i = offset + 1
            return {
                date: date,
                code: daily.weather_code ? daily.weather_code[i] : null,
                high: daily.temperature_2m_max ? daily.temperature_2m_max[i] : null,
                low: daily.temperature_2m_min ? daily.temperature_2m_min[i] : null
            }
        })
        if (nextDays.length !== 5)
            throw Error("Expected five forecast days")
        days = nextDays
        weather = result
        weatherError = ""
    }

    function condition(c) {
        if (typeof c !== "number") return "Unknown"
        if (c===0) return "Clear"
        if (c===1) return "Mostly clear"
        if (c===2) return "Partly cloudy"
        if (c===3) return "Overcast"
        if (c===45 || c===48) return "Fog"
        if (c>=51 && c<=57) return "Drizzle"
        if (c>=61 && c<=67) return "Rain"
        if (c>=71 && c<=77) return "Snow"
        if (c>=80 && c<=82) return "Showers"
        if (c===85 || c===86) return "Snow showers"
        if (c>=95) return "Thunderstorm"
        return "Unknown"
    }

    Process {
        id: forecast
        stderr: StdioCollector {
            onStreamFinished: if (text.trim() !== "") console.error("Weather curl:", text)
        }
        stdout: StdioCollector {
            onStreamFinished: {
                if (service.requestedUrl !== service.weatherUrl || service.refreshPending) return
                try {
                    service.parseForecast(text)
                } catch (error) {
                    console.error("Weather parsing:", error)
                    service.weatherError = "Forecast unavailable · retrying"
                }
            }
        }
    }

    Timer {
        interval: service.weatherError !== "" ? 30000 : 900000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: if (!forecast.running) service.refresh()
    }
}
