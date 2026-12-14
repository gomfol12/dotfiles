pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.services

PopupWindow {
    id: root

    required property var anchorWindow

    property bool popupOpen: false

    default property alias content: contentItem.data

    function openAt(cursorX: real): void {
        anchor.rect.x = Config.popupLeftForCursor(cursorX, implicitWidth, anchorWindow.width);
        anchor.rect.y = anchorWindow.height + Config.popup.barGap;
        popupOpen = true;
    }

    function open(): void {
        openAt((anchorWindow.width - implicitWidth) / 2);
    }

    function close(): void {
        popupOpen = false;
    }

    function toggle(): void {
        toggleAt((anchorWindow.width - implicitWidth) / 2);
    }

    function toggleAt(cursorX: real): void {
        if (popupOpen) {
            close();
        } else {
            openAt(cursorX);
        }
    }

    anchor.window: root.anchorWindow
    visible: root.popupOpen

    onClosed: close()

    HyprlandFocusGrab {
        id: focusGrab

        windows: [root]
        active: root.popupOpen

        onCleared: root.close()
    }

    Item {
        id: contentItem

        anchors.fill: parent
    }
}
