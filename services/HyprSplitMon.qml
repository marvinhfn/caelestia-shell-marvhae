pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Exposes the HyprSplitMon Hyprland plugin's persisted state — which
// profile (0-9) is active per half (~/.cache/hyprsplitmon/state) and which
// window is assigned to which (region, profile) slot
// (~/.cache/hyprsplitmon/windows) — so the bar can show DP-3's real,
// per-half workspace state instead of Hyprland's own workspace id, which
// stays fixed at 31 for both halves while HyprSplitMon's split is engaged.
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

    // HyprSplitMon's pseudo-fullscreen deliberately never sets Hyprland's own
    // real fullscreen state (see its design spec) — it just repositions a
    // window to cover its half, so it can keep its own size/position control
    // instead of handing it to Hyprland's native fullscreen handling. That
    // means `lastIpcObject.fullscreen` (what ContentWindow.qml's own
    // `hasFullscreen` normally checks) never reflects it. These two
    // properties are the only way the shell can know "this half is
    // pseudo-fullscreen" and react the same way it already does for real
    // fullscreen (collapsing its bar — see ContentWindow.qml's hasFullscreen).
    property bool leftFullscreen: false
    property bool rightFullscreen: false
    readonly property string fullscreenStatePath: `${Quickshell.env("XDG_CACHE_HOME") || `${Quickshell.env("HOME")}/.cache`}/hyprsplitmon/fullscreen`

    // windowMap[region][profile] = [address, ...] — which windows (by the
    // same hex address hyprctl/Quickshell both use) HyprSplitMon currently
    // has assigned to each of the 20 (region, profile) slots. Written by the
    // plugin on every recalculate(), so it's always as fresh as the last
    // meaningful change (window open/close/move/profile switch).
    property var windowMap: [[[], [], [], [], [], [], [], [], [], []], [[], [], [], [], [], [], [], [], [], []]]

    readonly property string windowMapPath: `${Quickshell.env("XDG_CACHE_HOME") || `${Quickshell.env("HOME")}/.cache`}/hyprsplitmon/windows`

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

    // The real HyprlandToplevel objects HyprSplitMon has assigned to one
    // (region, profile) slot — matched by address against windowMap, not
    // guessed. A stale address (window closed since the map was last
    // written) simply finds nothing and is skipped.
    function toplevelsForProfile(region: int, profile: int): list<var> {
        if (region < 0 || region > 1 || profile < 0 || profile > 9)
            return [];

        const addresses = windowMap[region][profile];
        if (!addresses || addresses.length === 0)
            return [];

        return addresses.map(addr => Hypr.toplevels.values.find(t => t.lastIpcObject.address === addr)).filter(t => t);
    }

    function parseWindowMap(contents: string): void {
        const next = [[[], [], [], [], [], [], [], [], [], []], [[], [], [], [], [], [], [], [], [], []]];

        for (const line of contents.split("\n")) {
            const parts = line.trim().split(" ");
            if (parts.length !== 3)
                continue;

            const address = parts[0];
            const region = parseInt(parts[1], 10);
            const profile = parseInt(parts[2], 10);
            if (isNaN(region) || isNaN(profile) || region < 0 || region > 1 || profile < 0 || profile > 9)
                continue;

            next[region][profile].push(address);
        }

        root.windowMap = next;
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

    function parseFullscreenState(contents: string): void {
        let left = false;
        let right = false;

        for (const line of contents.split("\n")) {
            const eq = line.indexOf("=");
            if (eq < 0)
                continue;

            const name = line.slice(0, eq);
            const value = line.slice(eq + 1).trim() === "1";

            if (name === "left")
                left = value;
            else if (name === "right")
                right = value;
        }

        root.leftFullscreen = left;
        root.rightFullscreen = right;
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

    FileView {
        path: root.windowMapPath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.parseWindowMap(text())
        onLoadFailed: root.parseWindowMap("")
    }

    FileView {
        path: root.fullscreenStatePath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.parseFullscreenState(text())
        onLoadFailed: {
            root.leftFullscreen = false;
            root.rightFullscreen = false;
        }
    }
}
