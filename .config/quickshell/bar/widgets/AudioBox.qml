pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Pipewire
import qs.services

BarBox {
    id: root

    required property var panelWindow

    implicitWidth: row.implicitWidth + Config.widget.horizontalPadding * 2
    implicitHeight: row.implicitHeight

    RowLayout {
        id: row
        anchors.centerIn: parent

        Item {
            implicitWidth: volumeRow.implicitWidth
            implicitHeight: volumeRow.implicitHeight

            RowLayout {
                id: volumeRow

                anchors.fill: parent

                IconImage {
                    implicitSize: Config.widget.iconSize
                    source: Qt.resolvedUrl(`${Quickshell.shellDir}/icons/${Audio.volumeIconName()}`)
                }

                Text {
                    text: Math.round(Audio.volume * 100) + "%"
                    color: Colors.foreground
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton) {
                        const pos = mapToItem(null, mouse.x, mouse.y);
                        sinkPicker.toggleAt(pos.x);
                    } else if (mouse.button === Qt.RightButton) {
                        Audio.toggleMute();
                    }
                }
            }

            WheelHandler {
                target: null
                acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad

                onWheel: wheel => {
                    const isMouseWheel = point.device.deviceType === PointerDevice.Mouse;
                    const direction = isMouseWheel
                        ? Config.audio.mouseScrollDirection
                        : Config.audio.touchpadScrollDirection;
                    const delta = (wheel.angleDelta.y / Config.audio.scrollWheelDelta)
                        * Config.audio.scrollVolumeStep * direction;
                    Audio.setVolume(Math.max(0, Math.min(1, Audio.volume - delta)));
                }
            }
        }

        IconImage {
            implicitSize: Config.audio.microphoneIconSize
            source: Qt.resolvedUrl(`${Quickshell.shellDir}/icons/${Audio.micIconName()}`)

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.LeftButton) {
                        const pos = mapToItem(null, mouse.x, mouse.y);
                        sourcePicker.toggleAt(pos.x);
                    } else if (mouse.button === Qt.RightButton) {
                        Audio.toggleMicMute();
                    }
                }
            }
        }
    }

    DevicePicker {
        id: sinkPicker

        anchorWindow: root.panelWindow
        deviceType: "sink"

        implicitWidth: Config.audio.devicePickerWidth
    }

    DevicePicker {
        id: sourcePicker

        anchorWindow: root.panelWindow
        deviceType: "source"

        implicitWidth: Config.audio.devicePickerWidth
    }
}
