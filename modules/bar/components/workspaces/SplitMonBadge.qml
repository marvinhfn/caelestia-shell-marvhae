pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Components
import Caelestia.Config
import qs.components
import qs.services

// A single DP-3 half's HyprSplitMon profile indicator: just the active
// profile number (0-9). Deliberately not a full Workspace delegate clone —
// HyprSplitMon hides/shows windows within one real Hyprland workspace, so
// there is no way to attribute an individual window icon to "the left half"
// or "the right half" from the shell side without plugin changes; showing
// the profile number alone is what's actually knowable here, and it's
// exactly the piece that was out of sync with the mainMod+digit hotkeys.
Item {
    id: root

    required property int profile

    implicitWidth: Tokens.sizes.bar.innerWidth
    implicitHeight: Tokens.sizes.bar.innerWidth

    StyledRect {
        anchors.fill: parent
        radius: Tokens.rounding.full
        color: Colours.tPalette.m3surfaceContainer
    }

    StyledText {
        anchors.centerIn: parent
        text: String(root.profile)
        color: Colours.palette.m3onSurface
        font.family: Tokens.font.workspaces
    }
}
