import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: root

    property bool dynamicColorsEnabled: false
    property color base: "#17151d"
    property color mantle: "#201929"
    property color crust: "#100d16"
    property color text: "#f4effa"
    property color subtext0: "#aaa2b6"
    property color subtext1: "#dbd1e4"
    property color surface0: "#24202c"
    property color surface1: "#3b3247"
    property color surface2: "#50435f"
    property color overlay0: "#766680"
    property color overlay1: "#91879d"
    property color overlay2: "#aaa2b6"
    property color blue: "#92a9d5"
    property color sapphire: "#89bdc4"
    property color peach: "#d8a88b"
    property color green: "#a1bea6"
    property color red: "#d0848e"
    property color mauve: "#bf9ecb"
    property color pink: "#dab9e2"
    property color yellow: "#d8bf8d"
    property color maroon: "#e69fa8"
    property color teal: "#89bdc4"

    property string rawJson: ""

    Process {
        id: themeReader
        command: ["cat", "/tmp/qs_colors.json"]
        stdout: StdioCollector {
            onStreamFinished: {
                let txt = this.text.trim();
                if (txt !== "" && txt !== root.rawJson) {
                    root.rawJson = txt;
                    try {
                        let c = JSON.parse(txt);
                        if (c.base) root.base = c.base;
                        if (c.mantle) root.mantle = c.mantle;
                        if (c.crust) root.crust = c.crust;
                        if (c.text) root.text = c.text;
                        if (c.subtext0) root.subtext0 = c.subtext0;
                        if (c.subtext1) root.subtext1 = c.subtext1;
                        if (c.surface0) root.surface0 = c.surface0;
                        if (c.surface1) root.surface1 = c.surface1;
                        if (c.surface2) root.surface2 = c.surface2;
                        if (c.overlay0) root.overlay0 = c.overlay0;
                        if (c.overlay1) root.overlay1 = c.overlay1;
                        if (c.overlay2) root.overlay2 = c.overlay2;
                        if (c.blue) root.blue = c.blue;
                        if (c.sapphire) root.sapphire = c.sapphire;
                        if (c.peach) root.peach = c.peach;
                        if (c.green) root.green = c.green;
                        if (c.red) root.red = c.red;
                        if (c.mauve) root.mauve = c.mauve;
                        if (c.pink) root.pink = c.pink;
                        if (c.yellow) root.yellow = c.yellow;
                        if (c.maroon) root.maroon = c.maroon;
                        if (c.teal) root.teal = c.teal;
                    } catch(e) {}
                }
            }
        }
    }

    Timer {
        interval: 1000
        running: root.dynamicColorsEnabled
        repeat: true
        triggeredOnStart: true
        onTriggered: themeReader.running = true
    }
}
