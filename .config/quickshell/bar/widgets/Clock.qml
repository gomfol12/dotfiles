pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.bar.widgets
import qs.services

BarBox {
    id: root

    required property var panelWindow

    fillColor: Colors.color0

    implicitWidth: clockLabel.implicitWidth + Config.clock.horizontalPadding * 2
    implicitHeight: clockLabel.implicitHeight

    Text {
        id: clockLabel
        anchors.fill: parent
        anchors.leftMargin: Config.clock.horizontalPadding
        anchors.rightMargin: Config.clock.horizontalPadding

        font.pixelSize: Config.font.size
        font.family: Config.font.family
        color: Colors.foreground
        verticalAlignment: Text.AlignVCenter

        text: Time.time
    }

    MouseArea {
        id: clickArea
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            const pos = mapToItem(null, mouse.x, mouse.y);
            clockPopup.toggleAt(pos.x);
        }
    }

    Popup {
        id: clockPopup
        anchorWindow: root.panelWindow

        implicitWidth: Config.clock.popupWidth
        implicitHeight: Config.clock.popupHeight

        Rectangle {
            anchors.fill: parent
            border.width: Config.bar.borderWidth
            border.color: Colors.color1
            color: Colors.background

            Column {
                anchors.fill: parent
                anchors.margins: Config.clock.popupPadding
                spacing: Config.clock.popupSpacing

                Text {
                    color: Colors.foreground
                    text: "yo"
                }
            }
        }
    }
}
