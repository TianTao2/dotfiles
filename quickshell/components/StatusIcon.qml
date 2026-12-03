import QtQuick
import QtQuick.Effects

Item {
    id: glyph

    property string kind: ""
    property string value: ""
    property color tint: "#dce1ea"

    implicitWidth: 20
    implicitHeight: 20

    readonly property real level: parseFloat(value)
    readonly property string iconName: {
        switch (kind) {
        case "cpu": return "cpu"
        case "ram": return "memory"
        case "wifi": return value === "" ? "wifi-off" : "wifi"
        case "volume":
            if (level === 0 || /mute/i.test(value)) return "volume-3"
            return level <= 50 ? "volume-2" : "volume"
        case "brightness":
            if (!Number.isFinite(level)) return "brightness"
            if (level <= 33) return "brightness-down"
            return level <= 66 ? "brightness-half" : "brightness-up"
        case "battery":
            if (value.includes("+")) return "battery-charging"
            if (!Number.isFinite(level)) return "battery"
            if (level <= 10) return "battery"
            if (level <= 25) return "battery-1"
            if (level <= 50) return "battery-2"
            if (level <= 75) return "battery-3"
            return "battery-4"
        case "weather": {
            if (value.trim() === "" || !Number.isFinite(Number(value))) return "cloud-off"
            const code = Number(value)
            if (code === 0 || code === 1) return "sun"
            if (code === 2) return "cloud-sun"
            if (code === 3) return "cloud"
            if (code === 45 || code === 48) return "cloud-fog"
            if ((code >= 71 && code <= 77) || code === 85 || code === 86) return "cloud-snow"
            if (code >= 95) return "cloud-storm"
            return "cloud-rain"
        }
        case "logout": return "logout"
        case "reboot": return "refresh"
        case "power": return "power"
        case "": return ""
        default: return "question-mark"
        }
    }

    Image {
        id: artwork
        anchors.fill: parent
        source: glyph.iconName === "" ? "" : Qt.resolvedUrl("../assets/icons/" + glyph.iconName + ".svg")
        sourceSize.width: Math.ceil(width * 2)
        sourceSize.height: Math.ceil(height * 2)
        fillMode: Image.PreserveAspectFit
        smooth: true
        visible: false
    }

    MultiEffect {
        anchors.fill: artwork
        source: artwork
        colorization: 1.0
        colorizationColor: glyph.tint
    }
}
