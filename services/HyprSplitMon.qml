pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Exposes the HyprSplitMon Hyprland plugin's persisted per-half profile
// state (~/.cache/hyprsplitmon/state, written by the plugin on every
// profile switch) so the bar can show DP-3's real active profile instead
// of Hyprland's own workspace id, which stays fixed at 31 for both halves
// while HyprSplitMon's split is engaged.
Singleton {
    id: root

    // The one real Hyprland workspace HyprSplitMon manages (see
    // `workspace = 31, layout:hyprsplitmon` in hyprland.conf) and the
    // monitor width at which it actually renders as two independent
    // halves (see SPLIT_RESOLUTION in HyprSplitMon's own source).
    readonly property int managedWsId: 31
    readonly property int splitWidth: 5120

    readonly property string statePath: `${Quickshell.env("XDG_CACHE_HOME") || `${Quickshell.env("HOME")}/.cache`}/hyprsplitmon/state`

    property int leftProfile: 0
    property int rightProfile: 0

    // True only when `monitor` is genuinely showing HyprSplitMon's two
    // independent halves right now — every other case (any other monitor,
    // DP-3 unsplit, DP-3 on any real workspace other than 31) must render
    // completely normally, so every caller of this function gets the exact
    // same answer rather than re-deriving the same two magic numbers.
    function splitActiveFor(monitor: HyprlandMonitor): bool {
        if (!monitor)
            return false;
        return (monitor.activeWorkspace?.id ?? -1) === managedWsId && (monitor.lastIpcObject.width ?? 0) >= splitWidth;
    }

    function parse(contents: string): void {
        let left = 0;
        let right = 0;

        for (const line of contents.split("\n")) {
            const eq = line.indexOf("=");
            if (eq < 0)
                continue;

            const name = line.slice(0, eq);
            const value = parseInt(line.slice(eq + 1), 10);
            if (isNaN(value))
                continue;

            if (name === "left")
                left = value;
            else if (name === "right")
                right = value;
        }

        root.leftProfile = left;
        root.rightProfile = right;
    }

    FileView {
        path: root.statePath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.parse(text())
        onLoadFailed: {
            root.leftProfile = 0;
            root.rightProfile = 0;
        }
    }
}
