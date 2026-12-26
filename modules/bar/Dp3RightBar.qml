pragma ComponentBehavior: Bound

import "components"
import "components/workspaces"
import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import qs.components
import qs.services
import qs.modules.bar.popouts as BarPopouts

// The right half's own bar, mirroring the layout of the real Bar.qml but
// with a fixed, non-configurable pair of entries — a workspace entry
// standing in for HyprSplitMon's right half, and the normal active-window
// display (globally meaningful, so showing it twice is correct, not
// duplicated-by-mistake: it always reflects whichever window actually has
// focus, left half or right). See Dp3RightBarWrapper.qml for how this gets
// anchored to DP-3's real right edge and reserves space there.
//
// Root is a plain Item with its own background — unlike the real Bar.qml,
// which relies entirely on ContentWindow.qml's shared "blob" background
// system (sized only for the left bar, see the design doc's disclosed
// gaps), this bar supplies its own so it isn't rendered transparent.
Item {
    id: root

    required property ShellScreen screen
    required property BarPopouts.Wrapper popouts
    required property bool fullscreen

    implicitWidth: layout.implicitWidth
    implicitHeight: layout.implicitHeight

    // m3surface (not m3surfaceContainer, which is the workspace-pill's own
    // lighter background) to match the real shell's background colour —
    // see ContentWindow.qml's `surfaceColour`. Rounded only on the left edge
    // (the one facing the desktop/windows, where the real left bar's "blob"
    // background organically curves into the main content) using the same
    // Config.border.rounding the blob itself uses, approximating that
    // transition with a plain rounded corner rather than the shader-based
    // blob system (see the design doc's disclosed gaps for why).
    StyledRect {
        anchors.fill: parent
        color: Colours.tPalette.m3surface
        topLeftRadius: Config.border.rounding
        bottomLeftRadius: Config.border.rounding
    }

    ColumnLayout {
        id: layout

        // Read by ActiveWindow.qml's maxHeight calc (`bar.vPadding`) — bar
        // is bound to this ColumnLayout below, not to the outer root Item.
        readonly property int vPadding: Tokens.padding.large

        anchors.fill: parent
        spacing: Tokens.spacing.medium

        EntryWrapper {
            kind: "workspaces"
            Layout.topMargin: layout.vPadding

            Dp3ProfileStrip {
                objectName: "dp3RightWorkspace"
                region: 1
                activeProfile: HyprSplitMon.rightProfile
            }
        }

        EntryWrapper {
            kind: "activeWindow"
            Layout.fillHeight: true
            Layout.bottomMargin: layout.vPadding

            ActiveWindow {
                objectName: "dp3RightActiveWindow"
                bar: layout
                monitor: Brightness.getMonitorForScreen(root.screen)
            }
        }

        component EntryWrapper: Item {
            required property string kind
            default property Item item
            readonly property string entryId: kind

            Layout.alignment: Qt.AlignHCenter

            implicitWidth: item?.implicitWidth ?? 0
            implicitHeight: item?.implicitHeight ?? 0

            children: item
        }
    }
}
