import QtQuick

Item {
    id: shape

    property bool flareLeft: true
    property bool flareRight: true
    property color fillColor: "#101216"
    property color strokeColor: "#303642"
    property real curve: 10

    Canvas {
        id: canvas

        anchors.fill: parent
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            let c = getContext("2d")
            c.clearRect(0, 0, width, height)
            let r = shape.curve
            let l = shape.flareLeft ? r : 0
            let b = width - (shape.flareRight ? r : 0)
            c.beginPath()
            c.moveTo(0, 0)
            c.lineTo(width, 0)

            if (shape.flareRight) c.quadraticCurveTo(b, 0, b, r)

            c.lineTo(b, height - (shape.flareRight ? r : 0))

            if (shape.flareRight) c.quadraticCurveTo(b, height, b-r, height)

            c.lineTo(l + (shape.flareLeft ? r : 0), height)

            if (shape.flareLeft) {
                c.quadraticCurveTo(l, height, l, height-r)
                c.lineTo(l, r)
                c.quadraticCurveTo(l, 0, 0, 0)
            } else c.lineTo(0, 0)

            c.closePath()
            c.fillStyle = shape.fillColor
            c.fill()
            c.strokeStyle = shape.strokeColor
            c.lineWidth = 1
            c.stroke()
        }
        Connections {
            target: shape

            function onFillColorChanged() { canvas.requestPaint() }
            function onStrokeColorChanged() { canvas.requestPaint() }
            function onFlareLeftChanged() { canvas.requestPaint() }
            function onFlareRightChanged() { canvas.requestPaint() }
            function onCurveChanged() { canvas.requestPaint() }
        }
    }
}
