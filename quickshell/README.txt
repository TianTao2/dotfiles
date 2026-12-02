Quickshell Islands — modular FreeBSD / Niri configuration
========================================================

Based on the uploaded working configuration (Quickshell 0.3.2).
Requires Niri, Quickshell, curl at /usr/local/bin/curl, and a D-Bus session.

INSTALL
Extract into a NEW directory, not over the old configuration. Test with:
    quickshell -p ~/.config/quickshell-refactored/shell.qml
Stop the existing shell first to avoid duplicate panels/tray watchers.
Keep the original configuration as a backup.

WHERE TO EDIT
Theme.qml                 Colours, font families/sizes, gaps, date format,
                          dock dimensions, popup padding, animation times.
shell.qml                 Screen-specific composition and shared services.
widgets/WorkspaceDock.qml Workspace layout and selection.
widgets/ClockDock.qml     Clock and curved edge attachment.
widgets/CalendarPopup.qml Calendar popup and month navigation/animation.
components/MonthGrid.qml  Calendar date cells.
widgets/WeatherForecast.qml Current weather and five-day forecast layout.
widgets/ForecastCard.qml  Individual weather icon, label and temperatures.
widgets/StatusDock.qml    Status order, spacing and power button.
widgets/TrayDock.qml      Tray visibility, spacing, icons and native menus.
widgets/PowerMenu.qml     Logout/reboot/shutdown commands.
widgets/ReservedSpace.qml Screen space reservation.
services/WeatherService.qml Location, API, parsing, retry intervals.
services/NiriService.qml  Niri event stream and workspace actions.
services/SystemStats.qml  CPU delta calculation and statistics parsing.
scripts/stats.sh          FreeBSD sysctl/mixer/ifconfig commands (wlan0).
components/StatusIcon.qml Vector icons.
components/Chip.qml       Shared clickable control.
components/DockShape.qml  Concave screen-edge shape.

NOTES
The original chip font (monospace, 13 px) and other font settings
(JetBrains Mono Nerd Font, 12 px) are preserved separately in Theme.qml.
Tray left/right clicks open a menu when one exists; middle click remains
secondary activation. UseQApplication is required; keep the startup pragma.
The forecast uses one record per day, five equal-width cards, constrained
condition labels and a single-line temperature string. Missing values are
shown as an em dash rather than a misleading zero. Actual weather conditions
are taken from the API, not inferred. Outside-click dismissal is immediate.

Validation: archive and script syntax checked; native Quickshell/FreeBSD
runtime not available in the build environment. Test before replacing old files.
