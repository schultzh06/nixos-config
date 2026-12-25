import QtQuick
import qs
import qs.bar

// 00:41 in big block digits, like tty-clock
Row {
    id: root
    property string text: ""
    property int pixel: 14
    spacing: pixel

    // One number per row, its bits are the three pixels: 5 is 101.
    readonly property var digits: ["75557", "26227", "71747", "71717", "55711", "74717", "74757", "71111", "75757", "75717"]

    Repeater {
        model: Array.from(root.text)
        Item {
            id: digit
            required property string modelData
            readonly property bool colon: modelData === ":"
            width: (colon ? 1 : 3) * root.pixel
            height: 5 * root.pixel
            Repeater {
                model: digit.colon ? 5 : 15
                Rectangle {
                    required property int index
                    readonly property int column: digit.colon ? 0 : index % 3
                    readonly property int line: digit.colon ? index : Math.floor(index / 3)
                    visible: digit.colon ? index === 1 || index === 3
                        : (Number(root.digits[Number(digit.modelData)][line]) >> (2 - column) & 1) === 1
                    x: column * root.pixel
                    y: line * root.pixel
                    width: root.pixel
                    height: root.pixel
                    color: Theme.c.accent
                }
            }
        }
    }
}
