import QtQuick
import Quickshell
import qs
import qs.bar
import qs.services as S

// What one monitor shows while locked
Item {
    id: root
    required property var auth // from lock.qml
    required property bool full // or just the background

    Backdrop { anchors.fill: parent }
    // clicks anywhere go back to the password
    MouseArea { anchors.fill: parent; onClicked: input.forceActiveFocus() }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Loader {
        anchors.centerIn: parent
        active: root.full
        sourceComponent: Column {
            spacing: Theme.ch(1.5)
            scale: Math.min(1, root.height * 0.94 / implicitHeight, root.width * 0.94 / implicitWidth)

            Digits {
                anchors.horizontalCenter: parent.horizontalCenter
                text: clock.date.toLocaleTimeString(Qt.locale("en_US"), "HH:mm")
            }
            T {
                anchors.horizontalCenter: parent.horizontalCenter
                height: Theme.fontSize * 2.4
                text: clock.date.toLocaleDateString(Qt.locale("en_US"), "dddd d MMMM").toLowerCase()
                    + (S.Fetch.unread > 0 ? `  ·  ${S.Fetch.unread} new ${S.Fetch.unread === 1 ? "message" : "messages"}` : "")
            }

            Box {
                id: fetchBox
                title: "fastfetch"
                Fetch {}
            }
            Row {
                spacing: Theme.ch(1.5)
                Box {
                    id: live
                    title: "live"
                    width: playing.visible ? implicitWidth : fetchBox.width
                    // the whole width when nothing plays, less the labels and numbers
                    Live { cells: playing.visible ? 24 : Math.min(most, Math.floor(fetchBox.width / Theme.cell) - 24) }
                }
                Box {
                    id: playing
                    title: "playing"
                    visible: S.Media.track !== ""
                    width: fetchBox.width - live.implicitWidth - parent.spacing
                    height: live.height
                    Playing { width: playing.width - 2 * Theme.ch(1.5) }
                }
            }
            Box {
                title: root.auth.checking ? "checking" : root.auth.note || "locked"
                width: fetchBox.width
                line: root.auth.checking ? Theme.c.yellow : root.auth.note ? Theme.c.red : Theme.c.accent
                Item {
                    width: fetchBox.width - 2 * Theme.ch(1.5)
                    height: Math.round(Theme.fontSize * 1.8)
                    T { id: label; height: parent.height; text: "password> "; color: Theme.c.accent; font.bold: true }
                    T {
                        id: dots
                        anchors.left: label.right
                        height: parent.height
                        text: "▪".repeat(Math.min(64, root.auth.password.length))
                    }
                    Rectangle {
                        anchors { left: dots.right; verticalCenter: parent.verticalCenter }
                        visible: !root.auth.checking
                        width: Theme.ch(1)
                        height: Theme.fontSize * 1.3
                        color: Theme.alpha(Theme.c.accent, 0.7)
                    }
                    T {
                        anchors.right: parent.right
                        height: parent.height
                        text: [root.auth.caps ? "CAPS" : "", root.auth.fails > 0 ? `${root.auth.fails} failed` : ""].filter(s => s).join("  ")
                        color: root.auth.caps ? Theme.c.yellow : Theme.c.subtext0
                    }
                }
            }
        }
    }

    // Takes the keys, on every monitor, since any of them can have the keyboard. The
    // dots above are all that is drawn of it.
    TextInput {
        id: input
        focus: true
        opacity: 0
        echoMode: TextInput.NoEcho
        readOnly: root.auth.checking
        text: root.auth.password
        onTextEdited: root.auth.type(text)
        onAccepted: root.auth.submit()
        Component.onCompleted: forceActiveFocus()
        Keys.onPressed: event => {
            // caps lock shows as a capital without shift, or a small letter with it
            const c = event.text;
            if (/^[a-z]$/i.test(c)) root.auth.caps = (c !== c.toLowerCase()) !== Boolean(event.modifiers & Qt.ShiftModifier);
            if (event.key === Qt.Key_Escape || event.key === Qt.Key_U && event.modifiers & Qt.ControlModifier) {
                if (!root.auth.checking) root.auth.type("");
                event.accepted = true;
            }
        }
        // the binding above ends with the first key, this keeps other monitors in step
        Connections {
            target: root.auth
            function onPasswordChanged() { if (input.text !== root.auth.password) input.text = root.auth.password; }
        }
    }
}
