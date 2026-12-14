pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.services

Popup {
    id: root

    required property string deviceType

    readonly property bool isSink: deviceType === "sink"

    implicitWidth: Config.audio.devicePickerWidth
    implicitHeight: list.implicitHeight + Config.audio.devicePickerExtraHeight

    function selectDevice(node): void {
        if (root.isSink)
            Audio.setDefaultSink(node);
        else
            Audio.setDefaultSource(node);

        root.close();
    }

    Rectangle {
        anchors.fill: parent

        color: Colors.background
        border.color: Colors.color1
        border.width: Config.bar.borderWidth

        Column {
            id: list

            anchors.fill: parent
            anchors.margins: Config.audio.devicePickerPadding
            spacing: Config.audio.devicePickerSpacing

            Repeater {
                model: Pipewire.nodes.values.filter(n => {
                    const isDevice = root.isSink ? n.isSink : !n.isSink;

                    return isDevice && n.audio !== null && !n.isStream;
                })

                Item {
                    id: entry

                    required property var modelData

                    readonly property bool selected: root.isSink ? modelData === Audio.sink : modelData === Audio.source

                    width: list.width
                    height: Config.audio.devicePickerItemHeight

                    Rectangle {
                        anchors.fill: parent

                        color: mouse.containsMouse ? Colors.color1 : "transparent"
                    }

                    Rectangle {
                        width: Config.audio.devicePickerIndicatorWidth
                        height: Config.audio.devicePickerIndicatorHeight

                        anchors.left: parent.left
                        anchors.leftMargin: Config.audio.devicePickerIndicatorMargin
                        anchors.verticalCenter: parent.verticalCenter

                        color: entry.selected ? Colors.color2 : "transparent"
                    }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: Config.audio.devicePickerTextMargin
                        anchors.right: parent.right
                        anchors.rightMargin: Config.audio.devicePickerTextMargin
                        anchors.verticalCenter: parent.verticalCenter

                        color: mouse.containsMouse ? Colors.background : Colors.foreground

                        text: entry.modelData.description || entry.modelData.name

                        elide: Text.ElideRight
                    }

                    MouseArea {
                        id: mouse

                        anchors.fill: parent

                        hoverEnabled: true

                        onClicked: {
                            root.selectDevice(entry.modelData);
                        }
                    }
                }
            }
        }
    }
}
