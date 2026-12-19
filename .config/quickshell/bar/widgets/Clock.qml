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

            Item {
                id: calendar

                anchors.fill: parent
                anchors.margins: Config.clock.popupPadding
                focus: true

                property int monthShift: 0
                property real wheelRemainder: 0
                readonly property var currentDate: calendarClock.date
                readonly property var viewingDate: new Date(currentDate.getFullYear(), currentDate.getMonth() + monthShift, 1)
                readonly property var calendarDays: {
                    const firstDay = new Date(viewingDate.getFullYear(), viewingDate.getMonth(), 1);
                    const mondayOffset = (firstDay.getDay() + 6) % 7;

                    return Array.from({ length: 42 }, (_, index) => {
                        const date = new Date(viewingDate.getFullYear(), viewingDate.getMonth(), index - mondayOffset + 1);
                        return {
                            day: date.getDate(),
                            inMonth: date.getMonth() === viewingDate.getMonth(),
                            isToday: date.getFullYear() === currentDate.getFullYear()
                                && date.getMonth() === currentDate.getMonth()
                                && date.getDate() === currentDate.getDate()
                        };
                    });
                }

                SystemClock {
                    id: calendarClock
                    precision: SystemClock.Minutes
                }

                Keys.onPressed: event => {
                    if (event.modifiers === Qt.NoModifier && event.key === Qt.Key_PageUp) {
                        monthShift--;
                        event.accepted = true;
                    } else if (event.modifiers === Qt.NoModifier && event.key === Qt.Key_PageDown) {
                        monthShift++;
                        event.accepted = true;
                    }
                }

                WheelHandler {
                    target: null
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: event => {
                        const delta = event.angleDelta.y || event.pixelDelta.y * Config.clock.calendarWheelPixelScale;
                        calendar.wheelRemainder += delta;
                        const monthSteps = Math.trunc(calendar.wheelRemainder / Config.clock.calendarWheelThreshold);
                        if (monthSteps !== 0) {
                            calendar.monthShift -= monthSteps;
                            calendar.wheelRemainder -= monthSteps * Config.clock.calendarWheelThreshold;
                        }
                        event.accepted = delta !== 0;
                    }
                }

                ColumnLayout {
                    anchors.fill: parent
                    spacing: Config.clock.calendarContentSpacing

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Config.clock.calendarHeaderSpacing

                        Text {
                            Layout.fillWidth: true
                            color: Colors.foreground
                            font.family: Config.font.family
                            font.pixelSize: Config.font.size
                            text: calendar.viewingDate.toLocaleDateString(Qt.locale(), "MMMM yyyy")
                            elide: Text.ElideRight

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: calendar.monthShift = 0
                            }
                        }

                        Rectangle {
                            implicitWidth: Config.clock.calendarNavigationButtonSize
                            implicitHeight: Config.clock.calendarNavigationButtonSize
                            radius: Config.clock.calendarNavigationButtonSize / 2
                            color: previousMonthMouse.containsMouse ? Colors.color8 : "transparent"

                            Text {
                                anchors.centerIn: parent
                                color: Colors.foreground
                                font.pixelSize: Config.font.size + Config.clock.calendarNavigationFontOffset
                                text: "‹"
                            }

                            MouseArea {
                                id: previousMonthMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: calendar.monthShift--
                            }
                        }

                        Rectangle {
                            implicitWidth: Config.clock.calendarNavigationButtonSize
                            implicitHeight: Config.clock.calendarNavigationButtonSize
                            radius: Config.clock.calendarNavigationButtonSize / 2
                            color: nextMonthMouse.containsMouse ? Colors.color8 : "transparent"

                            Text {
                                anchors.centerIn: parent
                                color: Colors.foreground
                                font.pixelSize: Config.font.size + Config.clock.calendarNavigationFontOffset
                                text: "›"
                            }

                            MouseArea {
                                id: nextMonthMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: calendar.monthShift++
                            }
                        }
                    }

                    GridLayout {
                        Layout.alignment: Qt.AlignHCenter
                        columns: 7
                        columnSpacing: Config.clock.calendarGridSpacing
                        rowSpacing: Config.clock.calendarGridSpacing

                        Repeater {
                            model: [1, 2, 3, 4, 5, 6, 7]

                            delegate: Text {
                                required property int modelData

                                Layout.preferredWidth: Config.clock.calendarCellWidth
                                Layout.preferredHeight: Config.clock.calendarCellHeight
                                color: Colors.color8
                                font.family: Config.font.family
                                font.pixelSize: Config.font.size + Config.clock.calendarWeekdayFontOffset
                                font.weight: Font.DemiBold
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                text: Qt.locale().dayName(modelData, Locale.ShortFormat).replace(/\.$/, "")
                            }
                        }

                        Repeater {
                            model: calendar.calendarDays

                            delegate: Rectangle {
                                required property var modelData

                                Layout.preferredWidth: Config.clock.calendarCellWidth
                                Layout.preferredHeight: Config.clock.calendarCellHeight
                                radius: Config.clock.calendarCellRadius
                                color: modelData.isToday
                                    ? Colors.color1
                                    : dayMouse.containsMouse ? Colors.color8 : "transparent"

                                Text {
                                    anchors.fill: parent
                                    color: modelData.isToday
                                        ? Colors.background
                                        : modelData.inMonth ? Colors.foreground : Colors.color8
                                    font.family: Config.font.family
                                    font.pixelSize: Config.font.size + Config.clock.calendarDayFontOffset
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    text: modelData.day
                                }

                                MouseArea {
                                    id: dayMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
