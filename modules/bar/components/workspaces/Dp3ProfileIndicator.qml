pragma ComponentBehavior: Bound

import QtQuick
import M3Shapes
import Caelestia.Components
import Caelestia.Config
import qs.components
import qs.services

// One DP-3 half's HyprSplitMon profile indicator: the active profile
// number (0-9), styled like a real focused Workspace delegate (see
// Workspace.qml's shapeComponent) so it doesn't look like an ad hoc badge.
// Deliberately not a full Workspace delegate clone — HyprSplitMon hides and
// shows windows within one real Hyprland workspace, so there is no way to
// attribute an individual window icon to "the left half" or "the right
// half" from the shell side without plugin changes; the profile number
// alone is what's actually knowable here.
Item {
    id: root

    required property int profile

    readonly property list<int> shapeList: [MaterialShape.Slanted, MaterialShape.Oval, MaterialShape.Pill, MaterialShape.Triangle, MaterialShape.Arrow, MaterialShape.Diamond, MaterialShape.Pentagon, MaterialShape.Gem, MaterialShape.VerySunny, MaterialShape.Sunny, MaterialShape.Cookie4Sided, MaterialShape.Cookie6Sided, MaterialShape.Cookie7Sided, MaterialShape.Cookie9Sided, MaterialShape.Cookie12Sided, MaterialShape.Clover4Leaf, MaterialShape.SoftBurst, MaterialShape.Ghostish]

    function reshuffle(): void {
        shape.shape = shapeList[Math.floor(Math.random() * shapeList.length)];
    }

    implicitWidth: Tokens.sizes.bar.innerWidth
    implicitHeight: Tokens.sizes.bar.innerWidth

    onProfileChanged: reshuffle()
    Component.onCompleted: reshuffle()

    MaterialShape {
        id: shape

        anchors.centerIn: parent
        implicitSize: Tokens.sizes.bar.innerWidth - Tokens.padding.small
        scale: 2 / 3

        color: Colours.palette.m3onSurface

        animationEasing: Tokens.anim.expressiveDefaultSpatial
        animationDuration: Tokens.anim.durations.expressiveDefaultSpatial * Tokens.anim.durations.scale

        Behavior on color {
            CAnim {}
        }
    }

    StyledText {
        anchors.centerIn: parent
        text: String(root.profile)
        color: Colours.palette.m3surface
        font.family: Tokens.font.workspaces
    }
}
