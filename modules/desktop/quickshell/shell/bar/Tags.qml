import QtQuick
import qs
import qs.services

// Tags in use, each with a column of dots for its windows (up to 4), then the
// layout. Left click shows a tag, right click adds it to the view.
Row {
    id: root
    required property Item bar
    required property string monitor
    readonly property var info: Mango.monitor(monitor)
    height: parent.height

    Repeater {
        model: (root.info?.tags ?? []).filter(t => t.is_active || t.client_count > 0)

        Segment {
            id: tag
            required property var modelData
            required property int index
            readonly property bool active: modelData.is_active
            readonly property color ink: active ? Theme.c.base : modelData.is_urgent ? Theme.c.red
                : hovered ? Theme.c.text : Theme.label
            bar: root.bar
            divider: index === 0 // only before the first tag
            color: active ? Theme.c.accent : hovered ? Theme.c.surface0 : "transparent"

            tipTitle: `tag ${modelData.index}`
            tip: () => Mango.onTag(root.monitor, modelData.index)
                .map(c => `${Mango.appName(c).padEnd(10)} ${c.title.slice(0, 50)}`).join("\n") || "empty"

            onClicked: Mango.dispatch("view", modelData.index, 0)
            onRightClicked: Mango.dispatch("toggleview", modelData.index)
            onScrolled: steps => Mango.dispatch(steps > 0 ? "viewtoleft_have_client" : "viewtoright_have_client")

            T {
                height: parent.height
                text: tag.modelData.index
                font.bold: tag.active
                color: tag.ink
            }
            T {
                height: parent.height
                text: ["", "⡀", "⡄", "⡆", "⡇"][Math.min(4, tag.modelData.client_count)]
                color: tag.ink
            }
        }
    }
}
