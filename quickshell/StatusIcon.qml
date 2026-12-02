import QtQuick

Canvas {
    id: glyph

    property string kind: ""
    property string value: ""
    property color tint: "#dce1ea"

    width: 16; height: 16

    onKindChanged: requestPaint()
    onValueChanged: requestPaint()
    onTintChanged: requestPaint()

    onPaint: {
        let c = getContext("2d")
        c.clearRect(0, 0, width, height)
        c.save()
        c.scale(width/24, height/24)
        c.strokeStyle = tint; c.fillStyle = tint
        c.lineWidth = 1.8; c.lineCap = "round"; c.lineJoin = "round"

        function line(points) {
            c.beginPath(); c.moveTo(points[0][0], points[0][1])
            for (let i=1;i<points.length;i++) c.lineTo(points[i][0],points[i][1])
            c.stroke()
        }

        function arc(x,y,r,a,b) {
            c.beginPath()
            c.arc(x,y,r,a,b)
            c.stroke()
        }

        let level = parseFloat(value)

        switch (kind) {
        case "battery":
            c.strokeRect(2,6,17,12); line([[22,10],[22,14]])

            if (Number.isFinite(level))
                c.fillRect(4,8,13*Math.max(0,Math.min(100,level))/100,8)

                if (value.includes("+")) {
                    c.strokeStyle="#101216"
                    line([[11,8],[8,12],[13,12],[10,16]])
                }
            break
        case "volume":
            line([[3,9],[7,9],[12,4],[12,20],[7,15],[3,15],[3,9]])

            if (level===0) {
                line([[16,9],[21,15]]); line([[21,9],[16,15]])
            }
            else {
                arc(12,12,5,-0.75,0.75); if(level>50) arc(12,12,9,-0.75,0.75)
            }
            break
        case "wifi":
            if (value === "") c.globalAlpha = 0.45

            arc(12,19,15,-2.35,-0.79)
            arc(12,19,10,-2.35,-0.79)
            arc(12,19,5,-2.35,-0.79)

            c.beginPath()
            c.arc(12,19,1,0,Math.PI*2)
            c.fill()

            c.globalAlpha = 1

            if (value === "") line([[3,3],[21,21]])
            break
        case "ram":
            c.strokeRect(2,6,20,11)

            for(let x=5;x<=17;x+=6) c.strokeRect(x,9,3,4)
            for(let x=5;x<=20;x+=3) line([[x,17],[x,20]])

            break
        case "cpu":
            c.strokeRect(5,5,14,14); c.strokeRect(9,9,6,6)

            for(let x=8;x<=16;x+=4) {
                line([[x,2],[x,5]]); line([[x,19],[x,22]]); line([[2,x],[5,x]]); line([[19,x],[22,x]])
            }
            break
        case "logout":
            line([[11,3],[4,3],[4,21],[11,21]])
            line([[9,12],[22,12],[17,7]])
            line([[22,12],[17,17]])
            break
        case "reboot":
            arc(12,12,8,-Math.PI/2,Math.PI*1.25)
            line([[12,1],[12,7],[18,7]])
            break
        case "power":
            arc(12,12,8,-Math.PI/3,4*Math.PI/3); line([[12,2],[12,12]])
            break
        }
        c.restore()
    }
}
