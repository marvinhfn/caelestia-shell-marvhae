pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Exposes the HyprSplitMon Hyprland plugin's persisted per-half profile
// state (~/.cache/hyprsplitmon/state, written by the plugin on every
// profile switch) so the bar can show DP-3's real active profile instead
// of Hyprland's own workspace id, which stays fixed at 31 for both halves
// while HyprSplitMon's split is engaged.
Singleton {
    id: root

    readonly property string statePath: `${Quickshell.env("XDG_CACHE_HOME") || `${Quickshell.env("HOME")}/.cache`}/hyprsplitmon/state`

    property int leftProfile: 0
    property int rightProfile: 0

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
