pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services

PopupWindow {
    id: level

    required property var menuHandle
    required property Item anchorItem
    required property var anchorWindow
    required property var rootClose
    property string placement: "right"   // "right" | "left" | "below"
    property string side: "right"        // decided once at the top, passed down unchanged
    property real cursorX: 0

    property var childEntry: null
    property var childLevel: null
    property bool anchorReady: false

    readonly property int levelWidth: Config.systray.menuWidth

    implicitWidth: levelWidth
    implicitHeight: column.implicitHeight + Config.systray.menuExtraHeight
    visible: anchorReady
    grabFocus: true
    color: "transparent"

    Component.onCompleted: {
        if (placement === "below") {
            anchor.window = anchorWindow;
            anchor.edges = Edges.Top | Edges.Left;
            anchor.gravity = Edges.Bottom | Edges.Right;
            anchor.rect.x = Config.popupLeftForCursor(cursorX, implicitWidth, anchorWindow.width);
            anchor.rect.y = anchorWindow.height + Config.popup.barGap;
        } else {
            anchor.item = anchorItem;
            anchor.edges = placement === "right" ? (Edges.Top | Edges.Left) : (Edges.Top | Edges.Right);
            anchor.gravity = placement === "left" ? (Edges.Bottom | Edges.Left) : (Edges.Bottom | Edges.Right);
        }
        anchor.adjustment = placement === "below" ? PopupAdjustment.Slide : PopupAdjustment.Flip | PopupAdjustment.Slide;
        anchorReady = true;
    }

    onClosed: {
        closeChild();
        level.rootClose();
    }

    function resolveIcon(icon) {
        if (typeof icon !== "string" || icon === "")
            return "";
        if (icon.startsWith("/") || icon.startsWith("file:") || icon.startsWith("image:") || icon.startsWith("qrc:"))
            return icon;
        return Quickshell.iconPath(icon, true);
    }

    function closeChild() {
        if (level.childLevel) {
            level.childLevel.visible = false;
            level.childLevel.destroy();
            level.childLevel = null;
            level.childEntry = null;
        }
    }

    function openChild(entry, entryItem) {
        if (level.childEntry === entry)
            return;
        closeChild();
        level.childEntry = entry;

        const marker = level.side === "right" ? entryItem.rightAnchor : entryItem.leftAnchor;

        Qt.callLater(() => {
            const comp = Qt.createComponent(Qt.resolvedUrl("TraySubmenu.qml"));
            if (comp.status === Component.Ready) {
                level.childLevel = comp.createObject(level, {
                    menuHandle: entry,
                    anchorItem: marker,
                    anchorWindow: level.anchorWindow,
                    rootClose: level.rootClose,
                    side: level.side,
                    cursorX: level.cursorX,
                    placement: level.side
                });
            } else {
                console.warn("TraySubmenu: failed to load submenu component:", comp.errorString());
            }
        });
    }

    QsMenuOpener {
        id: opener
        menu: level.menuHandle
    }

    Rectangle {
        anchors.fill: parent
        color: Colors.background
        border.width: Config.bar.borderWidth
        border.color: Colors.color1

        Column {
            id: column
            anchors.fill: parent
            anchors.margins: Config.systray.menuPadding
            spacing: Config.systray.menuSpacing

            Repeater {
                model: opener.children

                Item {
                    id: entryItem
                    required property var modelData
                    readonly property string iconSource: level.resolveIcon(modelData.icon)
                    readonly property bool isSeparator: modelData.isSeparator
                    readonly property bool hasButton: modelData.buttonType !== QsMenuButtonType.None
                    readonly property bool isChecked: modelData.checkState === Qt.Checked
                    readonly property bool isPartiallyChecked: modelData.checkState === Qt.PartiallyChecked
                    readonly property color indicatorColor: !modelData.enabled ? Colors.color8 : entryMouse.containsMouse ? Colors.background : Colors.foreground
                    readonly property alias rightAnchor: rightAnchor
                    readonly property alias leftAnchor: leftAnchor

                    width: column.width
                    height: isSeparator ? 1 : Config.systray.menuItemHeight

                    Item {
                        id: rightAnchor
                        width: 1
                        height: 1
                        anchors.left: parent.right
                        anchors.leftMargin: 2
                        anchors.top: parent.top
                    }

                    Item {
                        id: leftAnchor
                        width: 1
                        height: 1
                        anchors.right: parent.left
                        anchors.rightMargin: 2
                        anchors.top: parent.top
                    }

                    Rectangle {
                        anchors.fill: parent
                        visible: entryItem.isSeparator || entryMouse.containsMouse
                        color: Colors.color1
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.leftMargin: Config.systray.menuIconMargin
                        anchors.verticalCenter: parent.verticalCenter
                        width: Config.systray.menuIndicatorSize
                        height: Config.systray.menuIndicatorSize
                        radius: entryItem.modelData.buttonType === QsMenuButtonType.RadioButton ? width / 2 : 0
                        color: "transparent"
                        border.width: 1
                        border.color: entryItem.indicatorColor
                        visible: !entryItem.isSeparator && entryItem.hasButton

                        Text {
                            anchors.centerIn: parent
                            visible: entryItem.modelData.buttonType === QsMenuButtonType.CheckBox && (entryItem.isChecked || entryItem.isPartiallyChecked)
                            color: entryItem.indicatorColor
                            font.pixelSize: Config.systray.menuIndicatorSize
                            font.bold: true
                            text: entryItem.isPartiallyChecked ? "-" : "✓"
                        }

                        Rectangle {
                            anchors.centerIn: parent
                            width: Config.systray.menuIndicatorSize * 0.45
                            height: width
                            radius: width / 2
                            color: entryItem.indicatorColor
                            visible: entryItem.modelData.buttonType === QsMenuButtonType.RadioButton && entryItem.isChecked
                        }
                    }

                    IconImage {
                        anchors.left: parent.left
                        anchors.leftMargin: entryItem.hasButton ? Config.systray.menuIconMargin + Config.systray.menuIconSize + Config.systray.menuTextIconGap : Config.systray.menuIconMargin
                        anchors.verticalCenter: parent.verticalCenter
                        width: Config.systray.menuIconSize
                        height: Config.systray.menuIconSize
                        mipmap: false
                        backer.sourceSize: Qt.size(Math.ceil(width * Screen.devicePixelRatio), Math.ceil(height * Screen.devicePixelRatio))
                        visible: !entryItem.isSeparator && entryItem.iconSource !== ""
                        source: entryItem.iconSource
                    }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: entryItem.hasButton ? Config.systray.menuIconMargin + Config.systray.menuIconSize + Config.systray.menuTextIconGap + (entryItem.iconSource !== "" ? Config.systray.menuIconSize + Config.systray.menuTextIconGap : 0) : entryItem.iconSource !== "" ? Config.systray.menuIconMargin + Config.systray.menuIconSize + Config.systray.menuTextIconGap : Config.systray.menuTextMargin
                        anchors.right: submenuArrow.left
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !entryItem.isSeparator
                        color: {
                            if (entryItem.modelData.enabled) {
                                if (entryMouse.containsMouse) {
                                    Colors.background;
                                } else {
                                    Colors.foreground;
                                }
                            } else {
                                Colors.color8;
                            }
                        }
                        text: entryItem.modelData.text
                        elide: Text.ElideRight
                    }

                    IconImage {
                        id: submenuArrow
                        anchors.right: parent.right
                        anchors.rightMargin: Config.systray.submenuArrowMargin
                        anchors.verticalCenter: parent.verticalCenter
                        width: Config.systray.menuIconSize
                        height: Config.systray.menuIconSize
                        mipmap: false
                        backer.sourceSize: Qt.size(Math.ceil(width * Screen.devicePixelRatio), Math.ceil(height * Screen.devicePixelRatio))
                        visible: !entryItem.isSeparator && entryItem.modelData.hasChildren
                        source: entryMouse.containsMouse ? Qt.resolvedUrl(`${Quickshell.shellDir}/icons/right-arrow-dark`) : Qt.resolvedUrl(`${Quickshell.shellDir}/icons/right-arrow-light`)
                    }

                    MouseArea {
                        id: entryMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: !entryItem.isSeparator && entryItem.modelData.enabled
                        onEntered: {
                            if (entryItem.modelData.hasChildren)
                                level.openChild(entryItem.modelData, entryItem);
                            else
                                level.closeChild();
                        }
                        onClicked: {
                            if (!entryItem.modelData.hasChildren) {
                                entryItem.modelData.triggered();
                                level.rootClose();
                            }
                        }
                    }
                }
            }
        }
    }
}
