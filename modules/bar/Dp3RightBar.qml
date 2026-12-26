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
// with a fixed, non-configurable pair of entries — a workspace indicator
// standing in for HyprSplitMon's right-half profile number, and the normal
// active-window display (globally meaningful, so showing it twice is
// correct, not duplicated-by-mistake: it always reflects whichever window
// actually has focus, left half or right). See Dp3RightBarWrapper.qml for
// how this gets anchored to DP-3's real right edge and reserves space there.
ColumnLayout {
    id: root

    required property ShellScreen screen
    required property BarPopouts.Wrapper popouts
    required property bool fullscreen
    readonly property int vPadding: Tokens.padding.large

    spacing: Tokens.spacing.medium

    EntryWrapper {
        kind: "workspaces"
        Layout.topMargin: root.vPadding

        Dp3ProfileIndicator {
            objectName: "dp3RightWorkspaceIndicator"
            profile: HyprSplitMon.rightProfile
        }
    }

    EntryWrapper {
        kind: "activeWindow"
        Layout.fillHeight: true
        Layout.bottomMargin: root.vPadding

        ActiveWindow {
            objectName: "dp3RightActiveWindow"
            bar: root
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
