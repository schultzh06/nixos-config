import QtQuick
import qs
import qs.services

// How many notifications there are: new ones in the accent color
Segment {
    visible: Notifs.list.length > 0 || Notifs.dnd
    tipTitle: "notifications"
    tip: () => {
        const last = Notifs.list.slice(0, 5).map(n => `${n.app.slice(0, 10).padEnd(10)} ${n.summary.replace(/\s+/g, " ").slice(0, 40)}`);
        return [...last, "", `left history  middle clear  right ${Notifs.dnd ? "allow popups" : "do not disturb"}`].join("\n");
    }
    onClicked: Notifs.history = true
    onMiddleClicked: Notifs.clear()
    onRightClicked: Notifs.dnd = !Notifs.dnd

    T {
        height: parent.height
        text: Notifs.dnd ? "dnd" : "msg"
        color: Notifs.dnd ? Theme.c.yellow : Theme.label
    }
    T {
        height: parent.height
        visible: Notifs.list.length > 0
        text: ` ${Notifs.unread || Notifs.list.length}`
        font.bold: Notifs.unread > 0
        color: Notifs.unread > 0 ? Theme.c.accent : Theme.label
    }
}
