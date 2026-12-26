pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config

// One DP-3 half's page of HyprSplitMon profiles — mirrors Workspaces.qml's
// own paging exactly: `Config.bar.workspaces.shown` profiles visible at
// once, sliding to whichever page contains the active one (real workspaces
// there are 1-indexed, so its groupOffset subtracts/adds 1; profiles here
// are 0-indexed, so that offset-by-one simply isn't needed).
ColumnLayout {
    id: root

    required property int region
    required property int activeProfile

    readonly property int shown: Math.max(1, Math.min(10, Config.bar.workspaces.shown))
    readonly property int groupOffset: Math.floor(activeProfile / shown) * shown

    spacing: Tokens.spacing.extraSmall

    Repeater {
        model: root.shown

        delegate: Dp3ProfileSlot {
            required property int index

            Layout.alignment: Qt.AlignHCenter

            region: root.region
            profileNum: root.groupOffset + index
            activeProfile: root.activeProfile
        }
    }
}
