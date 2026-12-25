import QtQuick
import qs

// One block of the bar: text in a row, with a hover color, mouse buttons and a
// tooltip. Set `tip` to a function returning the tooltip's text.
Rectangle {
    id: root

    required property Item bar
    default property alias content: row.data
    property real pad: 1 // cells left and right
    property bool divider: true
    property string tipTitle: ""
    property var tip: null
    readonly property alias hovered: mouse.containsMouse

    signal clicked(var event)
    signal rightClicked
    signal middleClicked
    signal scrolled(int steps) // up is positive

    implicitWidth: row.implicitWidth + 2 * Theme.ch(pad)
    height: parent?.height ?? Theme.barHeight
    color: hovered ? Theme.c.surface0 : "transparent"

    Row {
        id: row
        x: Theme.ch(root.pad)
        height: parent.height
    }

    Rectangle {
        visible: root.divider
        width: 1
        height: parent.height
        color: Theme.c.surface1
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: event => {
            root.bar.hideTip(root);
            if (event.button === Qt.RightButton) root.rightClicked();
            else if (event.button === Qt.MiddleButton) root.middleClicked();
            else root.clicked(event);
        }
        // touchpads send many small steps
        property int wheelSum: 0
        onWheel: event => {
            wheelSum += event.angleDelta.y;
            const steps = Math.trunc(wheelSum / 120);
            if (steps === 0) return;
            wheelSum -= steps * 120;
            root.scrolled(steps);
        }
        onContainsMouseChanged: containsMouse && root.tip ? root.bar.showTip(root) : root.bar.hideTip(root)
    }
    Component.onDestruction: bar?.hideTip(root)
}
