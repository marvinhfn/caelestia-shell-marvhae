pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import M3Shapes
import Quickshell.Hyprland
import Caelestia.Config
import qs.components
import qs.services
import qs.utils

// One DP-3 half's own workspace entry: a focused-style indicator plus the
// real app icons for whichever windows are actually on that half right
// now — not a fake workspace id, since HyprSplitMon doesn't expose one for
// either half (both live on the same real Hyprland workspace). Instead,
// "which half" is recovered directly from each window's own on-screen
// position (HyprSplitMon already places every window with real
// coordinates), and hidden windows (the other, inactive profile, still
// nominally on this same real workspace) are excluded — see
// HyprSplitMon.toplevelsForSide().
Item {
    id: root

    required property HyprlandMonitor monitor
    required property string side

    readonly property var toplevels: HyprSplitMon.toplevelsForSide(monitor, side)
    readonly property int profile: side === "left" ? HyprSplitMon.leftProfile : HyprSplitMon.rightProfile

    readonly property list<int> shapeList: [MaterialShape.Slanted, MaterialShape.Oval, MaterialShape.Pill, MaterialShape.Triangle, MaterialShape.Arrow, MaterialShape.Diamond, MaterialShape.Pentagon, MaterialShape.Gem, MaterialShape.VerySunny, MaterialShape.Sunny, MaterialShape.Cookie4Sided, MaterialShape.Cookie6Sided, MaterialShape.Cookie7Sided, MaterialShape.Cookie9Sided, MaterialShape.Cookie12Sided, MaterialShape.Clover4Leaf, MaterialShape.SoftBurst, MaterialShape.Ghostish]

    function reshuffle(): void {
        shape.shape = shapeList[Math.floor(Math.random() * shapeList.length)];
    }

    implicitWidth: Tokens.sizes.bar.innerWidth
    implicitHeight: layout.implicitHeight

    onProfileChanged: reshuffle()
    Component.onCompleted: reshuffle()

    ColumnLayout {
        id: layout

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Tokens.spacing.extraSmall

        MaterialShape {
            id: shape

            Layout.alignment: Qt.AlignHCenter
            implicitSize: Tokens.sizes.bar.innerWidth - Tokens.padding.small
            scale: 2 / 3

            color: Colours.palette.m3onSurface

            animationEasing: Tokens.anim.expressiveDefaultSpatial
            animationDuration: Tokens.anim.durations.expressiveDefaultSpatial * Tokens.anim.durations.scale

            Behavior on color {
                CAnim {}
            }
        }

        Repeater {
            model: root.toplevels

            delegate: MaterialIcon {
                id: win

                required property var modelData

                Layout.alignment: Qt.AlignHCenter

                grade: 0
                horizontalAlignment: Text.AlignHCenter
                text: Icons.getAppCategoryIcon(modelData.lastIpcObject.class, "terminal")
                color: Colours.palette.m3onSurfaceVariant
            }
        }
    }
}
