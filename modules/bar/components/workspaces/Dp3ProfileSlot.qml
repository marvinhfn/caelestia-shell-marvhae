pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import M3Shapes
import Caelestia.Components
import Caelestia.Config
import qs.components
import qs.services
import qs.utils

// One HyprSplitMon profile slot (0-9) for one region of DP-3 — a LazyListView
// delegate (same contract as the real Workspace.qml: LazyListView.preferredHeight/
// visibleHeight set, so Dp3ActiveIndicator/Dp3OccupiedBg — copies of the real
// ActiveIndicator/OccupiedBg with their type check loosened — work unmodified).
// Always renders the shape indicator (Config.bar.workspaces.displayType's
// text/icon modes don't apply — there's no real workspace name or icon rule
// to key off for a profile number). Real app icons for occupied slots come
// from HyprSplitMon.toplevelsForProfile() — matched by window address, not
// guessed — so this never fabricates occupancy.
Item {
    id: root

    required property int index
    required property int region
    required property int profileNum
    required property int activeProfile

    readonly property var toplevels: HyprSplitMon.toplevelsForProfile(region, profileNum)
    readonly property bool isOccupied: toplevels.length > 0
    readonly property bool hasWindows: isOccupied && Config.bar.workspaces.showWindows && Config.bar.workspaces.maxWindowIcons > 0
    readonly property bool focused: profileNum === activeProfile

    readonly property color fgColour: focused || isOccupied || Config.bar.workspaces.occupiedBg ? Colours.palette.m3onSurface : Colours.layer(Colours.palette.m3outlineVariant, 2)

    readonly property list<int> shapeList: [MaterialShape.Slanted, MaterialShape.Oval, MaterialShape.Pill, MaterialShape.Triangle, MaterialShape.Arrow, MaterialShape.Diamond, MaterialShape.Pentagon, MaterialShape.Gem, MaterialShape.VerySunny, MaterialShape.Sunny, MaterialShape.Cookie4Sided, MaterialShape.Cookie6Sided, MaterialShape.Cookie7Sided, MaterialShape.Cookie9Sided, MaterialShape.Cookie12Sided, MaterialShape.Clover4Leaf, MaterialShape.SoftBurst, MaterialShape.Ghostish]

    function updateShape(): void {
        const shape = indicator.item as MaterialShape;
        if (!shape)
            return;

        if (focused)
            shape.shape = shapeList[Math.floor(Math.random() * shapeList.length)];
        else
            shape.shape = Qt.binding(() => isOccupied ? MaterialShape.Square : MaterialShape.Circle);
    }

    anchors.horizontalCenter: parent?.horizontalCenter
    LazyListView.preferredHeight: LazyListView.removing ? 0 : layout.implicitHeight + (hasWindows ? Tokens.padding.extraSmall : 0)
    LazyListView.visibleHeight: LazyListView.preferredHeight

    opacity: LazyListView.removing || LazyListView.adding ? 0 : 1

    onFocusedChanged: updateShape()
    Component.onCompleted: updateShape()

    Behavior on LazyListView.visibleHeight {
        Anim {}
    }

    Behavior on y {
        enabled: root.LazyListView.ready

        Anim {}
    }

    Behavior on opacity {
        Anim {
            type: Anim.DefaultEffects
        }
    }

    ColumnLayout {
        id: layout

        anchors.fill: parent
        spacing: 0

        Loader {
            id: indicator

            Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
            Layout.preferredHeight: Tokens.sizes.bar.innerWidth - Tokens.padding.small

            sourceComponent: MaterialShape {
                implicitSize: Tokens.sizes.bar.innerWidth - Tokens.padding.small

                color: root.fgColour
                scale: root.focused ? 2 / 3 : root.isOccupied ? 1 / 3 : 1 / 4

                animationEasing: Tokens.anim.expressiveDefaultSpatial
                animationDuration: Tokens.anim.durations.expressiveDefaultSpatial * Tokens.anim.durations.scale

                Behavior on color {
                    CAnim {}
                }

                Behavior on scale {
                    Anim {}
                }
            }

            onItemChanged: root.updateShape()
        }

        Loader {
            id: windows

            asynchronous: true

            Layout.fillWidth: true
            Layout.topMargin: -Tokens.spacing.extraSmall / 2
            Layout.preferredHeight: root.hasWindows && item ? (item as LazyListView).layoutHeight : 0

            visible: active
            active: root.hasWindows

            sourceComponent: LazyListView {
                spacing: 0
                implicitHeight: contentHeight
                cullDelegates: false
                removeDuration: Tokens.anim.durations.expressiveDefaultEffects

                model: ScriptModel {
                    values: {
                        const maxIcons = Config.bar.workspaces.maxWindowIcons;
                        return maxIcons > 0 ? root.toplevels.slice(0, maxIcons) : root.toplevels;
                    }
                }

                delegate: MaterialIcon {
                    id: win

                    required property var modelData
                    required property int index

                    grade: 0
                    horizontalAlignment: Text.AlignHCenter
                    text: Icons.getAppCategoryIcon(modelData.lastIpcObject.class, "terminal")
                    color: Colours.palette.m3onSurfaceVariant

                    opacity: LazyListView.adding || LazyListView.removing ? 0 : 1

                    Behavior on opacity {
                        Anim {
                            type: Anim.DefaultEffects
                        }
                    }

                    Behavior on y {
                        Anim {}
                    }
                }
            }
        }
    }
}
