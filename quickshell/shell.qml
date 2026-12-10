//@ pragma UseQApplication

import "."
import Quickshell
import QtQuick
import "widgets"
import "services"

ShellRoot {
    id: shell
    property date now: new Date()

    Theme {
        id: settings
    }
    NiriService {
        id: niriService
    }
    SystemStats {
        id: systemStats
    }
    AudioService {
        id: audioService
    }
    WeatherService {
        id: weatherBackend
    }

    NotificationService {
        id: notificationService
        limit: settings.notificationLimit
    }

    NotificationStack {
        screen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
        theme: settings
        notifications: notificationService.notifications
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: shell.now = new Date()
    }

    Variants {
        model: Quickshell.screens

        Scope {
            id: output
            required property var modelData

            ReservedSpace {
                screen: output.modelData
                theme: settings
            }

            WorkspaceDock {
                screen: output.modelData
                theme: settings
                niri: niriService
                stats: systemStats
            }

            ClockDock {
                id: clockDock
                screen: output.modelData
                theme: settings
                now: shell.now
                weatherService: weatherBackend
                onOpening: statusDock.closePopup()
            }

            StatusDock {
                id: statusDock
                screen: output.modelData
                theme: settings
                stats: systemStats
                audio: audioService
                onOpening: clockDock.closePopup()
            }

            TrayDock {
                screen: output.modelData
                theme: settings
                statusWidth: statusDock.width
            }
        }
    }
}
