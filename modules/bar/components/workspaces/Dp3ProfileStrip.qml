pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Caelestia.Config

// All 10 of one DP-3 half's HyprSplitMon profiles, shown as a fixed strip —
// mirrors Config.bar.workspaces.showUnoccupied's "always show every slot"
// behavior (placeholders for unoccupied, icons for occupied, active one
// highlighted), since that's the actual parity target: this region has no
// concept of "doesn't exist yet" the way a real workspace does — all 10
// profiles are always real, just empty or not.
ColumnLayout {
    id: root

    required property int region
    required property int activeProfile

    spacing: Tokens.spacing.extraSmall

    Repeater {
        model: 10

        delegate: Dp3ProfileSlot {
            required property int index

            Layout.alignment: Qt.AlignHCenter

            region: root.region
            profileNum: index
            activeProfile: root.activeProfile
        }
    }
}
