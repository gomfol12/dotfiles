pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.SystemTray as Tray
import Quickshell.Widgets
import qs.services

BarBox {
    id: root

    required property var panelWindow
    property var activeItem: null
    property var activeMenu: null

    implicitWidth: trayRow.implicitWidth + Config.bar.boxMargin * 2

    function openMenu(item, anchorItem, cursorX) {
        if (activeItem === item) {
            closeMenu();
            return;
        }
        closeMenu();
        activeItem = item;

        const growRight = cursorX < (panelWindow.width / 2);

        Qt.callLater(() => {
            activeMenu = menuComponent.createObject(root, {
                menuHandle: item.menu,
                anchorItem: anchorItem,
                cursorX: cursorX,
                placement: "below",
                side: growRight ? "right" : "left"
            });
        });
    }

    function closeMenu() {
        if (activeMenu) {
            activeMenu.visible = false;
            activeMenu.destroy();
            activeMenu = null;
        }
        activeItem = null;
    }

    Component {
        id: menuComponent
        TraySubmenu {
            anchorWindow: root.panelWindow
            rootClose: root.closeMenu
        }
    }

    Row {
        id: trayRow
        anchors.centerIn: parent
        spacing: Config.systray.iconSpacing

        Repeater {
            model: Tray.SystemTray.items

            Item {
                id: trayItem

                required property var modelData

                property bool showTooltip: false
                property real hoverCursorX: 0

                width: Config.systray.iconSize + Config.systray.itemPadding
                height: Config.bar.boxHeight

                IconImage {
                    anchors.centerIn: parent
                    width: Config.systray.iconSize
                    height: Config.systray.iconSize
                    mipmap: false
                    backer.sourceSize: Qt.size(Math.ceil(width * Screen.devicePixelRatio), Math.ceil(height * Screen.devicePixelRatio))
                    source: {
                        const icon = trayItem.modelData.icon;
                        if (typeof icon !== "string" || icon === "")
                            return "";
                        return icon.startsWith("/") || icon.startsWith("file:") || icon.startsWith("image:") || icon.startsWith("qrc:") ? icon : Quickshell.iconPath(icon, true);
                    }
                }

                MouseArea {
                    id: trayMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.RightButton) {
                            trayItem.modelData.activate();
                        } else if (mouse.button === Qt.MiddleButton) {
                            trayItem.modelData.secondaryActivate();
                        } else if (mouse.button === Qt.LeftButton && trayItem.modelData.hasMenu) {
                            const pos = trayMouse.mapToItem(null, mouse.x, mouse.y);
                            root.openMenu(trayItem.modelData, trayItem, pos.x);
                        }
                    }

                    onContainsMouseChanged: {
                        if (containsMouse) {
                            const pos = trayMouse.mapToItem(null, trayMouse.mouseX, trayMouse.mouseY);
                            trayItem.hoverCursorX = pos.x;
                            tooltipDelay.restart();
                        } else {
                            tooltipDelay.stop();
                            trayItem.showTooltip = false;
                        }
                    }
                }

                Timer {
                    id: tooltipDelay
                    interval: 400
                    onTriggered: trayItem.showTooltip = true
                }

                PopupWindow {
                    id: trayTooltip
                    anchor.window: root.panelWindow
                    anchor.rect.x: Config.popupLeftForCursor(trayItem.hoverCursorX, implicitWidth, root.panelWindow.width)
                    anchor.rect.y: root.panelWindow.height + Config.popup.barGap
                    visible: trayItem.showTooltip
                    color: "transparent"
                    implicitWidth: ttText.implicitWidth + Config.systray.tooltipHorizontalPadding * 2
                    implicitHeight: ttText.implicitHeight + Config.systray.tooltipVerticalPadding * 2

                    Rectangle {
                        anchors.fill: parent
                        color: Colors.background
                        border.color: Colors.color1
                        border.width: Config.bar.borderWidth
                        Text {
                            id: ttText
                            anchors.centerIn: parent
                            color: Colors.foreground
                            text: trayItem.modelData.tooltipTitle || trayItem.modelData.title
                        }
                    }
                }
            }
        }
    }
}
