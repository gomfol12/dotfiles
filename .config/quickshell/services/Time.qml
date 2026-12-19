pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import QtQuick

Singleton {
    id: root

    readonly property string time: {
        const date = clock.date;
        const localizedDate = new Date(date.getFullYear(), date.getMonth(), date.getDate(), date.getHours(), date.getMinutes());
        return localizedDate.toLocaleString(Qt.locale(), "ddd d MMMM, HH:mm").replace(/^(\S+)\./, "$1");
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}
