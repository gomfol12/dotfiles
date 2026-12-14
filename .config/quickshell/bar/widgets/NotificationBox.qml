pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC
import Quickshell
import Quickshell.Widgets
import Quickshell.Io
import qs.services

BarBox {
    id: root

    required property var panelWindow

    readonly property int historyMaxHeight: Math.max(Config.notifications.historyMinHeight, (root.panelWindow.screen?.height ?? 1080) - root.panelWindow.height - Config.popup.barGap - Config.notifications.historyMargin)

    readonly property int historyHeight: Math.min(historyMaxHeight, Math.max(Config.notifications.historyMinHeight, historyHeader.implicitHeight + historyList.contentHeight + Config.notifications.historySpacing + 2 * Config.notifications.historyMargin + 2 * Config.bar.borderWidth))

    NotificationPopup {
        panelWindow: root.panelWindow
    }

    implicitWidth: bell.implicitWidth + Config.widget.horizontalPadding * 2
    fillColor: Notifications.unreadCount > 0 ? Colors.color7 : Colors.color0

    Item {
        id: bell
        anchors.centerIn: parent

        implicitWidth: bellImage.implicitWidth
        implicitHeight: bellImage.implicitHeight

        IconImage {
            id: bellImage
            implicitSize: Config.widget.iconSize
            source: Notifications.unreadCount > 0 ? Qt.resolvedUrl(`${Quickshell.shellDir}/icons/bell-dark`) : Qt.resolvedUrl(`${Quickshell.shellDir}/icons/bell-light`)
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            const pos = mapToItem(null, mouse.x, mouse.y);
            historyPopup.toggleAt(pos.x);
        }
    }

    Popup {
        id: historyPopup
        anchorWindow: root.panelWindow
        onPopupOpenChanged: if (popupOpen)
            Notifications.markRead()

        implicitWidth: Config.notifications.historyWidth
        implicitHeight: root.historyHeight

        Rectangle {
            anchors.fill: parent
            border.width: Config.bar.borderWidth
            border.color: Colors.color1
            color: Colors.background

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: Config.notifications.historyMargin
                spacing: Config.notifications.historySpacing

                RowLayout {
                    id: historyHeader

                    Layout.fillWidth: true

                    Text {
                        Layout.fillWidth: true
                        color: Colors.foreground
                        font.pixelSize: Config.font.size
                        font.family: Config.font.family
                        font.bold: true
                        text: "Notifications"
                    }

                    Text {
                        color: Colors.color1
                        font.pixelSize: Config.font.size
                        font.family: Config.font.family
                        text: "Clear"

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Notifications.clear()
                        }
                    }
                }

                ListView {
                    id: historyList

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: Config.notifications.historyListSpacing
                    model: Notifications.notifications

                    // no bounce.
                    boundsBehavior: Flickable.StopAtBounds
                    boundsMovement: Flickable.StopAtBounds

                    // more responsive scrolling
                    flickDeceleration: 10000
                    maximumFlickVelocity: 3000

                    WheelHandler {
                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                        onWheel: function (event) {
                            const step = 100;
                            const maxY = Math.max(0, historyList.contentHeight - historyList.height);
                            historyList.contentY = Math.max(0, Math.min(maxY, historyList.contentY - event.angleDelta.y / 120 * step));
                        }
                    }

                    Timer {
                        id: scrollBarHideTimer

                        interval: 800
                        onTriggered: historyScrollBar.recentlyScrolled = false
                    }

                    onContentYChanged: {
                        historyScrollBar.recentlyScrolled = true;
                        scrollBarHideTimer.restart();
                    }

                    QQC.ScrollBar.vertical: QQC.ScrollBar {
                        id: historyScrollBar

                        property bool recentlyScrolled: false

                        policy: QQC.ScrollBar.AlwaysOn
                        interactive: true
                        implicitWidth: Config.notifications.scrollbarWidth
                        padding: 1

                        background: null

                        contentItem: Rectangle {
                            implicitWidth: Config.notifications.scrollbarThumbWidth
                            implicitHeight: Config.notifications.scrollbarThumbHeight
                            color: historyScrollBar.pressed ? Colors.foreground : Colors.color1
                            opacity: historyScrollBar.size < 1 && (historyScrollBar.recentlyScrolled || historyScrollBar.hovered || historyScrollBar.pressed) ? 1 : 0

                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 150
                                }
                            }
                        }
                    }

                    delegate: Rectangle {
                        id: historyEntry

                        required property var modelData

                        width: ListView.view.width
                        height: content.implicitHeight + Config.notifications.entryPadding * 2
                        color: Colors.color0

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Notifications.dismiss(historyEntry.modelData)
                        }

                        NotificationContent {
                            id: content

                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.margins: Config.notifications.entryPadding

                            appName: historyEntry.modelData.appName
                            summary: historyEntry.modelData.summary
                            body: historyEntry.modelData.body
                            image: Notifications.notificationImage(historyEntry.modelData)
                            notification: historyEntry.modelData

                            collapsedBodyLines: Config.notifications.collapsedBodyLines
                            actionColor: Colors.background
                            actionHeight: Config.notifications.actionHeight
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: Notifications.notificationCount === 0
                        color: Colors.foreground
                        font.pixelSize: Config.font.size
                        font.family: Config.font.family
                        text: "No notifications"
                    }
                }
            }
        }
    }
}
