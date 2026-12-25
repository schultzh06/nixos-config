import QtQuick
import qs
import qs.bar

// one [two] three: h/l or a click picks
Line {
    id: root
    property var options: []
    property int index: 0
    property color ink: Theme.c.accent
    signal picked(int index)

    onAdjusted: dir => picked(Math.max(0, Math.min(options.length - 1, index + dir)))

    Repeater {
        model: root.options
        T {
            id: option
            required property string modelData
            required property int index
            readonly property bool chosen: index === root.index
            height: parent.height
            text: chosen ? `[${modelData}]` : ` ${modelData} `
            color: chosen ? root.ink : Theme.c.overlay0
            MouseArea {
                anchors.fill: parent
                onClicked: { root.list.current = root; root.picked(option.index); root.activated(); }
            }
        }
    }
}
