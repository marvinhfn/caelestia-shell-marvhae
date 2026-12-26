pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia
import Caelestia.Components
import Caelestia.Config
import qs.components
import qs.services

// One DP-3 half's page of HyprSplitMon profiles — a structural port of
// Workspaces.qml itself (same ClipRect background, LazyListView, OccupiedBg/
// ActiveIndicator treatment, click-to-switch), keyed by HyprSplitMon profile
// number instead of real Hyprland workspace id, since neither this component
// nor its two halves exist as real workspaces Hyprland itself knows about.
// Pages `Config.bar.workspaces.shown` profiles at a time, sliding to whichever
// group contains the active one — the same math Workspaces.qml uses for
// `groupOffset`, just without the real-workspace version's 1-indexed
// adjustment (profiles are 0-9, workspaces are 1-N).
ClipRect {
    id: root

    required property int region
    required property int activeProfile

    readonly property int shown: Math.max(1, Math.min(10, Config.bar.workspaces.shown))
    readonly property int groupOffset: Math.floor(activeProfile / shown) * shown
    readonly property int activeIdx: activeProfile - groupOffset

    readonly property var slots: {
        CUtils.dependency(profiles.itemsDirty);
        return Array.from({
            length: shown
        }, (_, i) => profiles.itemAtIndex(i));
    }

    implicitWidth: Tokens.sizes.bar.innerWidth
    implicitHeight: profiles.layoutHeight + profiles.anchors.margins * 2

    color: Colours.tPalette.m3surfaceContainer
    radius: Tokens.rounding.full

    Loader {
        asynchronous: true
        opacity: Config.bar.workspaces.occupiedBg ? 1 : 0
        active: opacity > 0

        anchors.fill: parent
        anchors.margins: Tokens.padding.extraSmall

        sourceComponent: Dp3OccupiedBg {
            workspaces: root.slots
            wsSpacing: profiles.spacing
        }

        Behavior on opacity {
            Anim {
                type: Anim.DefaultEffects
            }
        }
    }

    LazyListView {
        id: profiles

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.extraSmall
        implicitHeight: contentHeight

        spacing: Tokens.spacing.extraSmall
        removeDuration: Tokens.anim.durations.expressiveDefaultEffects

        model: ScriptModel {
            values: Array.from({
                length: root.shown
            }, (_, i) => i)
        }

        delegate: Dp3ProfileSlot {
            region: root.region
            profileNum: root.groupOffset + index
            activeProfile: root.activeProfile
        }
    }

    Loader {
        asynchronous: true
        anchors.left: profiles.left
        anchors.right: profiles.right
        active: Config.bar.workspaces.activeIndicator

        sourceComponent: Dp3ActiveIndicator {
            activeWs: {
                CUtils.dependency(profiles.itemsDirty);
                return profiles.itemAtIndex(root.activeIdx);
            }
            mask: profiles
        }
    }

    MouseArea {
        anchors.fill: profiles
        onClicked: event => {
            const slot = profiles.itemAt(event.x, event.y) as Dp3ProfileSlot;
            if (!slot)
                return;
            // The dispatcher subtracts 1 before using the number (it's
            // written to match the 1-indexed $mainMod+digit keybinds, where
            // "1" means internal profile 0) -- profileNum is already that
            // internal 0-indexed value, so it needs +1 here, confirmed live
            // via `hyprctl dispatch "splitmon:workspace N"` against the
            // actual state file: without this, clicking slot 0 did nothing
            // (profile -1 is rejected) and every other slot landed one
            // profile short of the one actually clicked.
            Hypr.dispatch(`splitmon:workspace ${slot.profileNum + 1}`);
        }
    }

    Behavior on implicitHeight {
        Anim {}
    }
}
