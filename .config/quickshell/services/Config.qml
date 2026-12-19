pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property var font: QtObject {
        property string family: "Inconsolata Nerd Font"
        property int size: 16
    }

    readonly property var bar: QtObject {
        property int boxHeight: 26
        property int boxMargin: 4
        property int spacing: 8
        property int borderWidth: 2
        readonly property int height: boxHeight + boxMargin * 2
    }

    readonly property var popup: QtObject {
        property int barGap: 4
        property int edgeMargin: 2
    }

    readonly property var widget: QtObject {
        property int horizontalPadding: 6
        property int iconSize: 16
    }

    readonly property var clock: QtObject {
        property int horizontalPadding: 10
        property int popupWidth: 284
        property int popupHeight: 300
        property int popupPadding: 12
        property int popupSpacing: 6
        property int calendarContentSpacing: 5
        property int calendarHeaderSpacing: 4
        property int calendarGridSpacing: 4
        property int calendarNavigationButtonSize: 30
        property int calendarNavigationFontOffset: 4
        property int calendarCellWidth: 32
        property int calendarCellHeight: 30
        property int calendarCellRadius: 8
        property int calendarWeekdayFontOffset: -2
        property int calendarDayFontOffset: -1
        property int calendarWheelThreshold: 120
        property real calendarWheelPixelScale: 3
    }

    readonly property var notifications: QtObject {
        property int historyWidth: 360
        property int historyMargin: 12
        property int historyMinHeight: 120
        property int historySpacing: 8
        property int historyListSpacing: 6
        property int entryPadding: 10
        property int collapsedBodyLines: 3

        property int toastWidth: 360
        property int toastPadding: 12
        property int toastSpacing: 8
        property int collapsedSummaryLines: 2
        property int collapsedToastBodyLines: 3
        property int expandedLines: 1000
        property int imageWidth: 96
        property int imageHeight: 64
        property int actionHeight: 24
        property int contentSpacing: 8
        property int imageTextSpacing: 10
        property int textSpacing: 2
        property int actionSpacing: 6
        property int scrollbarWidth: 6
        property int scrollbarThumbWidth: 4
        property int scrollbarThumbHeight: 24
        readonly property int toastLineHeight: root.font.size + 4
    }

    readonly property var systray: QtObject {
        property int iconSize: 20
        property int iconSpacing: 4
        property int itemPadding: 4
        property int tooltipHorizontalPadding: 8
        property int tooltipVerticalPadding: 4
        property int menuWidth: 220
        property int menuPadding: 4
        property int menuSpacing: 2
        property int menuItemHeight: 28
        property int menuIconSize: 18
        property int menuIndicatorSize: 14
        property int menuIconMargin: 6
        property int menuTextIconGap: 6
        property int menuTextMargin: 8
        property int submenuArrowMargin: 6
        property int menuExtraHeight: 8
    }

    readonly property var audio: QtObject {
        property int microphoneIconSize: 14
        property int scrollWheelDelta: 120
        property real scrollVolumeStep: 0.01
        property int mouseScrollDirection: 1
        property int touchpadScrollDirection: -1
        property int devicePickerWidth: 220
        property int devicePickerExtraHeight: 8
        property int devicePickerPadding: 4
        property int devicePickerSpacing: 2
        property int devicePickerItemHeight: 26
        property int devicePickerIndicatorWidth: 3
        property int devicePickerIndicatorHeight: 16
        property int devicePickerIndicatorMargin: 2
        property int devicePickerTextMargin: 6
    }

    readonly property var network: QtObject {
        property int iconSize: 14
    }

    readonly property var title: QtObject {
        property int contentMargin: 2
        property int tabSpacing: 3
        property int minTabWidth: 90
    }

    readonly property var workspace: QtObject {
        property int occupiedMarkerSize: 4
        property int spacing: 0
    }

    function popupLeftForCursor(cursorX: real, popupWidth: real, screenWidth: real): real {
        const maxX = Math.max(0, screenWidth - popupWidth - root.popup.edgeMargin);
        const minX = Math.min(root.popup.edgeMargin, maxX);
        return Math.max(minX, Math.min(cursorX, maxX));
    }

    property var system: QtObject {
        property string primaryMonitor: Quickshell.env("PRIMARY")
        property string hostname: ""
        property string networkInterface: ""
    }

    function isDesktop(): bool {
        return root.system.hostname === Quickshell.env("HOSTNAME_DESKTOP");
    }

    function isLaptop(): bool {
        return root.system.hostname === Quickshell.env("HOSTNAME_LAPTOP");
    }

    Process {
        id: hostnameProcess

        command: ["hostname"]

        stdout: StdioCollector {
            onStreamFinished: {
                root.system.hostname = text.trim();

                if (root.isDesktop()) {
                    root.system.networkInterface = "enp37s0";
                } else if (root.isLaptop()) {
                    root.system.networkInterface = "wlp170s0";
                }
            }
        }
    }

    Component.onCompleted: {
        hostnameProcess.running = true;
    }
}
