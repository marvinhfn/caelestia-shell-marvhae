pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import M3Shapes
import Caelestia.Config
import qs.components
import qs.services
import qs.utils

// One HyprSplitMon profile slot (0-9) for one region of DP-3 — mirrors
// Workspace.qml's own occupied/focused/placeholder visual logic exactly
// (same shape list, same scale/shape-by-state rules) so a profile strip
// looks like a normal workspace strip, just keyed by HyprSplitMon profile
// instead of real Hyprland workspace id. Real app icons for occupied slots
// come from HyprSplitMon.toplevelsForProfile() — matched by window address,
// not guessed — so this never fabricates occupancy.
Item {
    id: root

    required property int region
    required property int profileNum
    required property int activeProfile

    readonly property var toplevels: HyprSplitMon.toplevelsForProfile(region, profileNum)
    readonly property bool isOccupied: toplevels.length > 0
    readonly property bool focused: profileNum === activeProfile

    readonly property color fgColour: focused || isOccupied ? Colours.palette.m3onSurface : Colours.layer(Colours.palette.m3outlineVariant, 2)

    readonly property list<int> shapeList: [MaterialShape.Slanted, MaterialShape.Oval, MaterialShape.Pill, MaterialShape.Triangle, MaterialShape.Arrow, MaterialShape.Diamond, MaterialShape.Pentagon, MaterialShape.Gem, MaterialShape.VerySunny, MaterialShape.Sunny, MaterialShape.Cookie4Sided, MaterialShape.Cookie6Sided, MaterialShape.Cookie7Sided, MaterialShape.Cookie9Sided, MaterialShape.Cookie12Sided, MaterialShape.Clover4Leaf, MaterialShape.SoftBurst, MaterialShape.Ghostish]

    function updateShape(): void {
        if (focused)
            shape.shape = shapeList[Math.floor(Math.random() * shapeList.length)];
        else
            shape.shape = isOccupied ? MaterialShape.Square : MaterialShape.Circle;
    }

    implicitWidth: Tokens.sizes.bar.innerWidth
    implicitHeight: layout.implicitHeight

    onFocusedChanged: updateShape()
    onIsOccupiedChanged: updateShape()
    Component.onCompleted: updateShape()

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
            scale: root.focused ? 2 / 3 : root.isOccupied ? 1 / 3 : 1 / 4

            color: root.fgColour

            animationEasing: Tokens.anim.expressiveDefaultSpatial
            animationDuration: Tokens.anim.durations.expressiveDefaultSpatial * Tokens.anim.durations.scale

            Behavior on color {
                CAnim {}
            }

            Behavior on scale {
                Anim {}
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
                color: root.fgColour
            }
        }
    }
}
