import "."
import Quickshell
import Quickshell.Io
import Quickshell.Services.SystemTray
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ShellRoot {
    id: root
    property var now: new Date()
    property var workspaces: []

    property var previousCpu: []
    property string cpu: "?"
    property string ram: "?"
    property string battery: "?"
    property string volume: "?"
    property string wifi: ""

    property var weather: null
    property string weatherError: "Loading forecast…"
    property string weatherUrl: "https://api.open-meteo.com/v1/
        forecast?latitude=49.1951&longitude=16.6068&current=temperature_2m,weather_code&daily=weather_code,temperature_2m_max,
        temperature_2m_min&timezone=Europe%2FPrague&forecast_days=6"

    property color bg: "#101216"
    property color fg: "#dce1ea"
    property color muted: "#9299a7"
    property color accent: "#a8b8d5"

    function run(args) {
        Quickshell.execDetached(args)
    }

    function condition(c) {
        if(c===0) return "Clear"
        if(c===1) return "Mostly clear"
        if(c===2) return "Partly cloudy"
        if(c===3) return "Overcast"
        if(c===45 || c===48) return "Fog"
        if(c>=51 && c<=57) return "Drizzle"
        if(c>=61 && c<=67) return "Rain"
        if(c>=71 && c<=77) return "Snow"
        if(c>=80 && c<=82) return "Showers"
        if(c===85 || c===86) return "Snow showers"
        if(c>=95) return "Thunderstorm"
        return "Unknown"
    }

    function parseStats(s) {
        let v = {}; s.trim().split("\n").forEach(line => { let i=line.indexOf("="); if(i>=0) v[line.slice(0,i)]=line.slice(i+1) })
        let a=(v.cpu || "").trim().split(/\s+/).map(Number)

        if(a.length===5 && a.every(x=>Number.isFinite(x))) {
            if(previousCpu.length===5) {
                let d=a.map((x,i)=>x-previousCpu[i])
                let t=d.reduce((x,y)=>x+y,0)

                if(t>0)
                    cpu=Math.round(100*(t-d[4])/t)+"%"
            }
            previousCpu=a
        }

        ram=v.ram && v.ram!=="?" ? v.ram+"%" : "?"
        volume=v.volume && v.volume!=="?" ? v.volume+"%" : "?"
        battery=Number(v.battery)>=0 && v.battery!=="" ? v.battery+"%"+(v.ac==="1"?" +":"") : "N/A"
        wifi = v.wifi || ""
    }

    function workspaceEvent(line) {
        try {
            let event = JSON.parse(line)
            if (event.WorkspacesChanged) {
                workspaces = event.WorkspacesChanged.workspaces
            } else if (event.WorkspaceActivated) {
                let change = event.WorkspaceActivated
                let target = workspaces.find(w => w.id === change.id)

                if (!target) return

                workspaces = workspaces.map(w => {
                    let copy = Object.assign({}, w)
                    if (w.output === target.output) copy.is_active = w.id === change.id
                    if (change.focused) copy.is_focused = w.id === change.id
                    return copy
                })
            }
        } catch(e) {
            console.warn("Workspace IPC:", e)
        }
    }

    Process {
        id: ws
        command: ["niri", "msg", "--json", "event-stream"]
        running: true
        stdout: SplitParser { onRead: line => root.workspaceEvent(line) }
    }
    Timer { interval: 1000; repeat: true; running: true; onTriggered: if (!ws.running) ws.running = true }
    Process { id: stats; command: ["/bin/sh", Quickshell.shellDir+"/stats.sh"]; stdout: StdioCollector { onStreamFinished: root.parseStats(text) } }
    Process {
        id: forecast
        command: ["curl","-fsS","--max-time","15",root.weatherUrl]
        stdout: StdioCollector { 
            onStreamFinished: {
                try {
                    let w=JSON.parse(text)
                    if(!w.current || !w.daily)
                        throw Error("No forecast")
                        root.weather=w; root.weatherError=""
                    } catch(e) {
                        root.weatherError="Forecast unavailable · retrying"
                    }
                }
            }
        }

    Timer { interval: 1000; repeat: true; running: true; triggeredOnStart: true; onTriggered: { root.now=new Date() } }
    Timer { interval: 2000; repeat: true; running: true; triggeredOnStart: true; onTriggered: if(!stats.running) stats.running=true }
    Timer { interval: 900000; repeat: true; running: true; triggeredOnStart: true; onTriggered: if(!forecast.running) forecast.running=true }

    Variants {
        model: Quickshell.screens

        Scope {
            id: output
            required property var modelData
            property int monthOffset: 0
            property var month: new Date(root.now.getFullYear(),root.now.getMonth()+monthOffset,1)
            property var localWorkspaces: root.workspaces.filter(w=>w.output===modelData.name).sort((a,b)=>a.idx-b.idx)

            PanelWindow {
                screen: output.modelData

                anchors {
                    top: true
                    left: true
                }
                
                margins {
                    top: 3
                    left: 3
                }

                implicitWidth: Math.max(40, workspaceRow.implicitWidth+22)
                implicitHeight: 36
                color: "transparent"
                exclusionMode: ExclusionMode.Ignore

                Rectangle {
                    anchors.fill: parent
                    radius: 10
                    color: root.bg
                    border.color: "#303642"
                    Row { id: workspaceRow; anchors.centerIn: parent; spacing: 3
                        Repeater {
                            model: output.localWorkspaces
                            Chip {
                                required property var modelData
                                label: modelData.name || String(modelData.idx)
                                selected: modelData.is_active
                                onClicked: root.run(["niri","msg","action","focus-workspace",String(modelData.name || modelData.idx)])
                            }
                        }
                    }
                }
            }

            PanelWindow {
                screen: output.modelData

                anchors {
                    top: true
                    left: true
                    right: true
                }

                implicitHeight: 39
                exclusiveZone: 39
                color: "transparent"
                mask: Region {}
            }

            PanelWindow {
                id: centerDock

                screen: output.modelData

                anchors.top: true
                
                implicitWidth: clock.implicitWidth + 32
                implicitHeight: 36
                exclusionMode: ExclusionMode.Ignore
                color: "transparent"

                DockShape {
                    anchors.fill: parent
                    fillColor: root.bg
                    Chip {
                        id: clock
                        anchors.centerIn: parent
                        label: Qt.formatDateTime(root.now,"ddd, dd MMM  ·  HH:mm")
                        onClicked: {
                            powerPopup.visible=false; output.monthOffset=0; calendarPopup.visible=!calendarPopup.visible
                        }
                    }
                }

                PopupWindow {
                    id: calendarPopup

                    anchor.window: centerDock
                    anchor.rect.x: (centerDock.width - width) / 2
                    anchor.rect.y: centerDock.height

                    grabFocus: true
                    visible: false

                    implicitWidth: 400
                    implicitHeight: calendarColumn.implicitHeight + 32
                    color: "transparent"
                    onVisibleChanged: {
                        if (visible) calendarPopupReveal.restart()
                        else {
                            calendarPopupReveal.stop(); monthSlide.stop(); currentMonthGrid.x = 0
                        }
                    }

                    Item {
                        anchors.fill: parent
                        clip: true

                        Rectangle {
                            id: calendarPopupSurface

                            width: parent.width
                            height: parent.height

                            color: root.bg; radius: 10; border.color: "#303642"
                            ParallelAnimation {
                                id: calendarPopupReveal

                                NumberAnimation {
                                    target: calendarPopupSurface; property: "y"; from: -28; to: 0; duration: 210; easing.type: Easing.OutCubic
                                }
                                NumberAnimation {
                                    target: calendarPopupSurface; property: "opacity"; from: 0; to: 1; duration: 180; easing.type: Easing.OutCubic
                                }
                            }

                            ColumnLayout {
                                id: calendarColumn

                                anchors.fill: parent
                                anchors.margins: 16
                                spacing: 10
                                
                                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#303642" }
                                RowLayout {
                                    Layout.fillWidth: true
                                    Chip { label: "‹"; onClicked: monthViewport.shift(-1) }
                                    Text {
                                        Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter
                                        text: Qt.formatDate(output.month,"MMMM yyyy")
                                        color: root.fg
                                        font.pixelSize: 16
                                    }
                                    Chip { label: "›"; onClicked: monthViewport.shift(1) }
                                }

                                Item {
                                    id: monthViewport

                                    Layout.fillWidth: true
                                    implicitHeight: currentMonthGrid.implicitHeight
                                    clip: true

                                    property date oldMonth: output.month
                                    property int direction: 1

                                    function shift(step) {
                                        monthSlide.stop()
                                        oldMonth = output.month
                                        direction = step
                                        output.monthOffset += step
                                        monthSlide.restart()
                                    }

                                    MonthGrid {
                                        id: oldMonthGrid
                                        width: parent.width
                                        month: monthViewport.oldMonth
                                        todayDate: root.now
                                        visible: monthSlide.running
                                        fg: root.fg; muted: root.muted; accent: root.accent; bg: root.bg
                                    }

                                    MonthGrid {
                                        id: currentMonthGrid
                                        width: parent.width
                                        month: output.month
                                        todayDate: root.now
                                        fg: root.fg; muted: root.muted; accent: root.accent; bg: root.bg
                                    }

                                    ParallelAnimation {
                                        id: monthSlide
                                        NumberAnimation {
                                            target: oldMonthGrid
                                            property: "x"
                                            from: 0
                                            to: -monthViewport.direction * monthViewport.width
                                            duration: 230
                                            easing.type: Easing.OutCubic
                                        }
                                        NumberAnimation {
                                            target: currentMonthGrid
                                            property: "x"
                                            from: monthViewport.direction * monthViewport.width
                                            to: 0
                                            duration: 230
                                            easing.type: Easing.OutCubic
                                        }
                                    }
                                }

                                Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: "#303642" }
                                Text { text: "BRNO  /  WEATHER"; color: root.muted; font.pixelSize: 11; font.letterSpacing: 1 }
                                Text {
                                    text: root.weather ?
                                        Math.round(root.weather.current.temperature_2m)+"°C  ·  "+root.condition(root.weather.current.weather_code)
                                        : root.weatherError
                                    color: root.fg
                                    font.pixelSize: 20
                                }
                                Text { visible: root.weather!==null && root.weatherError!==""; text: root.weatherError+" (cached)"; color: root.muted }
                                RowLayout {
                                    Layout.fillWidth: true; spacing: 4; visible: root.weather!==null
                                    Repeater {
                                        model: root.weather ? 5 : 0
                                        Rectangle {
                                            required property int index; Layout.fillWidth: true; implicitHeight: 83; radius: 7; color: "#232730"
                                            Column {
                                                anchors.centerIn: parent; spacing: 5
                                                Text {
                                                    anchors.horizontalCenter: parent.horizontalCenter
                                                    text: Qt.formatDate(new Date(root.weather.daily.time[index+1]+"T12:00:00"),"ddd")
                                                    color: root.muted
                                                    font.pixelSize: 12
                                                }
                                                Text {
                                                    anchors.horizontalCenter: parent.horizontalCenter
                                                    text: root.condition(root.weather.daily.weather_code[index+1])
                                                    color: root.fg
                                                    font.pixelSize: 10
                                                }
                                                Text {
                                                    anchors.horizontalCenter: parent.horizontalCenter
                                                    text: Math.round(root.weather.daily.temperature_2m_max[index+1])+"°
                                                        / "+Math.round(root.weather.daily.temperature_2m_min[index+1])+"°"
                                                    color: root.accent
                                                    font.pixelSize: 12
                                                }
                                            }
                                        }
                                    }
                                }
                                Text { text: "Forecast: Open-Meteo"; color: root.muted; font.pixelSize: 10 }
                            }
                        }
                    }
                }
            }

            PanelWindow {
                id: trayDock

                screen: output.modelData

                anchors {
                    top: true
                    right: true
                }

                margins {
                    top: 3
                    right: statusDock.width + 6
                }

                visible: SystemTray.items.values.length > 0

                implicitHeight: 36
                implicitWidth: trayRow.implicitWidth + 20

                exclusionMode: ExclusionMode.Ignore
                color: "transparent"

                Rectangle {
                    anchors.fill: parent
                    radius: 10
                    color: root.bg
                    border.color: "#303642"

                    Row {
                        id: trayRow

                        anchors.centerIn: parent
                        spacing: 8

                        Repeater {
                            model: SystemTray.items

                            delegate: Item {
                                id: trayItem

                                required property var modelData

                                width: 22
                                height: 26

                                Rectangle {
                                    anchors.fill: parent
                                    radius: 5

                                    color: trayMouse.containsMouse
                                        ? "#303642"
                                        : "transparent"

                                    Behavior on color {
                                        ColorAnimation {
                                            duration: 120
                                        }
                                    }
                                }

                                Image {
                                    anchors.centerIn: parent

                                    width: 18
                                    height: 18

                                    source: trayItem.modelData.icon

                                    sourceSize.width: 18
                                    sourceSize.height: 18

                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                }

                                QsMenuAnchor {
                                    id: trayMenu

                                    menu: trayItem.modelData.menu
                                    anchor.window: trayDock

                                    anchor.rect.x: trayRow.x + trayItem.x
                                    anchor.rect.y: trayDock.height
                                }

                                MouseArea {
                                    id: trayMouse

                                    anchors.fill: parent
                                    hoverEnabled: true

                                    cursorShape: Qt.PointingHandCursor

                                    acceptedButtons: Qt.LeftButton
                                        | Qt.RightButton
                                        | Qt.MiddleButton

                                    onClicked: function(mouse) {
                                        if (mouse.button === Qt.RightButton) {
                                            if (trayItem.modelData.hasMenu)
                                                trayMenu.open()
                                        } else if (mouse.button === Qt.MiddleButton) {
                                            trayItem.modelData.secondaryActivate()
                                        } else {
                                            if (trayItem.modelData.onlyMenu) {
                                                if (trayItem.modelData.hasMenu)
                                                    trayMenu.open()
                                            } else {
                                                trayItem.modelData.activate()
                                            }
                                        }
                                    }

                                    onWheel: function(wheel) {
                                        trayItem.modelData.scroll(
                                            wheel.angleDelta.y !== 0
                                                ? wheel.angleDelta.y
                                                : wheel.angleDelta.x,
                                            wheel.angleDelta.y === 0
                                        )
                                    }

                                    ToolTip.visible: containsMouse
                                        && !trayMenu.visible

                                    ToolTip.delay: 500

                                    ToolTip.text: trayItem.modelData.tooltipTitle
                                        || trayItem.modelData.title
                                }
                            }
                        }
                    }
                }
            }

            PanelWindow {
                id: statusDock

                screen: output.modelData

                anchors {
                    top: true
                    right: true
                }

                margins {
                    top: 3
                    right: 3
                }

                implicitWidth: statusRow.implicitWidth+22
                implicitHeight: 36
                exclusionMode: ExclusionMode.Ignore
                color: "transparent"

                Rectangle {
                    anchors.fill: parent
                    radius: 10
                    color: root.bg
                    border.color: "#303642"
                    RowLayout {
                        id: statusRow
                        anchors.centerIn: parent
                        spacing: 12
                        Repeater {
                            model: [
                                {kind: "cpu", value: root.cpu},
                                {kind: "ram", value: root.ram},
                                {kind: "volume", value: root.volume},
                                {kind: "wifi", value: root.wifi},
                                {kind: "battery", value: root.battery}
                            ]
                            Row {
                                required property var modelData
                                spacing: 4
                                height: implicitHeight
                                Layout.alignment: Qt.AlignVCenter
                                StatusIcon { anchors.verticalCenter: parent.verticalCenter; kind: modelData.kind; value: modelData.value; tint: root.fg }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: modelData.kind !== "wifi" || modelData.value !== ""
                                    text: modelData.value; textFormat: Text.PlainText; color: root.fg
                                    font.pixelSize: 12
                                    font.family: "monospace"
                                }
                            }
                        }
                        Chip {
                            iconKind: "power"
                            selected: powerPopup.visible
                            onClicked: { calendarPopup.visible=false; powerPopup.visible=!powerPopup.visible }
                        }
                    }
                }

                PopupWindow {
                    id: powerPopup

                    anchor.window: rightDock
                    anchor.rect.x: rightDock.width - width
                    anchor.rect.y: rightDock.height

                    grabFocus: true
                    visible: false

                    implicitWidth: 170
                    implicitHeight: powerColumn.implicitHeight + 12
                    color: "transparent"

                    onVisibleChanged: {
                        if (visible) powerPopupReveal.restart()
                        else powerPopupReveal.stop()
                    }

                    Item {
                        anchors.fill: parent
                        clip: true
                        Rectangle {
                            id: powerPopupSurface
                            width: parent.width
                            height: parent.height
                            color: root.bg; radius: 10; border.color: "#303642"
                            ParallelAnimation {
                                id: powerPopupReveal
                                NumberAnimation { target: powerPopupSurface; property: "y"; from: -28; to: 0; duration: 210; easing.type: Easing.OutCubic }
                                NumberAnimation { target: powerPopupSurface; property: "opacity"; from: 0; to: 1; duration: 180; easing.type: Easing.OutCubic }
                            }
                            ColumnLayout {
                                id: powerColumn
                                anchors.fill: parent
                                anchors.margins: 6
                                spacing: 4

                                Chip {
                                    Layout.fillWidth: true; iconKind: "logout"
                                    label: "Log out"
                                    onClicked: { powerPopup.visible=false; root.run(["niri","msg","action","quit"]) }
                                }
                                Chip {
                                    Layout.fillWidth: true
                                    iconKind: "reboot"
                                    label: "Reboot"
                                    onClicked: { powerPopup.visible=false; root.run(["/sbin/shutdown","-r","now"]) }
                                }
                                Chip {
                                    Layout.fillWidth: true
                                    iconKind: "power"
                                    label: "Shutdown"
                                    onClicked: { powerPopup.visible=false; root.run(["/sbin/shutdown","-p","now"]) }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
