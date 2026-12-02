Quickshell Islands — FreeBSD / Niri
Copy shell.qml, Chip.qml, StatusIcon.qml and stats.sh into a clean ~/.config/quickshell directory.
Requires Quickshell, Niri, curl; no Linux utilities or doas required.
Start: quickshell -p ~/.config/quickshell/shell.qml
Click clock to toggle calendar and weather. Click power symbol to toggle menu.
Power actions execute immediately except Niri logout, which retains confirmation.
Weather location: edit weatherUrl in shell.qml. Forecast is tomorrow through day five.
RAM is estimated as total pages minus free and inactive pages. CPU uses counter deltas.
Wi-Fi interface defaults to wlan0. Mixer uses the default audio device.
A transparent input-masked panel reserves 36 px; expandable islands overlay windows.

V3: flush top edge, centered controls, power menu icons, event-driven Niri workspaces.
Requires Qt 6.7+ for per-corner rectangle radii.

V5: concave top-edge joins, 210 ms popup reveal, 230 ms directional calendar slide.
Copy all files, including DockShape.qml, MonthGrid.qml and qmldir.
Outside-click dismissal remains immediate to preserve the compositor grab.
