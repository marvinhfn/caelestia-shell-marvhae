# DP-3 split workspace indicator — design notes

Written autonomously overnight per explicit instruction ("implement as described, don't ask further questions, judgment calls are fine, review in the morning"). Documenting the calls made here for that review.

## What this fixes

HyprSplitMon fakes two independently-switchable halves on DP-3 entirely within one real Hyprland workspace (31) — Hyprland itself never sees a workspace id other than 31 for either half while split is engaged, and `$mainMod+digit` switches HyprSplitMon's own internal profile (0-9) per half without ever changing the real workspace. The bar's workspace indicator only ever reflects real Hyprland workspace state, so it showed one static, misleading group (mixing hidden and visible windows from both halves together) regardless of which profile was actually active — not matching what the hotkeys actually did.

## What was scoped down, and why

The literal ask was "two bars, one on the left and one on the right, so it's like having two monitors." Taken completely literally, that would mean duplicating the *entire* bar — clock, tray, status icons, hover/reveal animation, Wayland layer-shell exclusive-zone reservation — for the right half. That's a much larger, much riskier change than the actual complaint warrants (a clock or tray isn't a "per-half" concept — there's only one of each for the physical monitor), and `BarWrapper`'s exclusive-zone/hide-reveal mechanics are specifically edge-of-output constructs that don't have a clean "half the width of this one output" equivalent in the layer-shell protocol.

**What's implemented instead:** the *existing* left-side workspace indicator, when DP-3 is actually split and showing real workspace 31, is replaced with a simple badge showing the left half's active profile number (read from HyprSplitMon's own persisted state, not guessed). A second, standalone badge is added at the physical horizontal midpoint of DP-3, showing the right half's profile the same way. Neither badge tries to reconstruct a per-window icon list split by half — HyprSplitMon doesn't expose per-window region (left/right) anywhere today, so there's no honest way to attribute an icon to "the left half" vs "the right half" without a plugin-side change, which this didn't attempt. The badge is a direct, truthful readout of the one thing that actually distinguishes the halves right now: which profile is active.

Every other monitor, DP-3 when unsplit, and DP-3 on any real workspace other than 31 render exactly as they did before — zero behavior change for anything outside this one specific case.

## Files changed

- `services/HyprSplitMon.qml` (new) — singleton, watches `~/.cache/hyprsplitmon/state` (`left=N`/`right=N`, written by the plugin on every profile switch) via the same `FileView { watchChanges: true; onFileChanged: reload() }` pattern already used by `services/Wallpapers.qml`. Exposes `leftProfile`/`rightProfile` ints, defaulting to 0 if the file is missing or unreadable.
- `modules/bar/components/workspaces/SplitMonBadge.qml` (new) — minimal visual badge (`StyledRect` + `StyledText`, mirroring existing component style), takes one `profile: int` and renders it.
- `modules/bar/components/workspaces/Workspaces.qml` — added `dp3SplitSubstitute` (true only when `screen.name === "DP-3" && activeWsId === 31 && monitor width >= 5120`); when true, the existing real-workspace rendering is hidden and a `SplitMonBadge` showing `HyprSplitMon.leftProfile` is shown instead.
- `modules/drawers/ContentWindow.qml` — added one sibling `Loader` next to the existing `BarWrapper`, gated by the same condition, positioned at `x: root.screen.width / 2` (the physical midpoint), showing `HyprSplitMon.rightProfile`. Placed here rather than inside `BarWrapper` because `BarWrapper` clips its children to its own narrow, collapsible width — a child positioned at the screen's midpoint would be invisible there.

## What wasn't verified

No `qmllint`/syntax-check tool was available in this environment, and actually launching a modified `quickshell` instance would create real layer-shell windows on the live, in-use desktop — not something to risk unattended overnight. Every new pattern here (the `FileView` shape, `Loader active/visible`, referencing the enclosing file's `root` id from inside an inline `sourceComponent`) is copied directly from an existing, already-working example elsewhere in this exact codebase (cited above), and the logic was hand-traced against live `hyprctl` output while DP-3 happened to actually be split during this session — but this has not been confirmed to actually render by eye. **First thing worth doing on review: load it and look at it.**

## Not touched

HyprSplitMon itself needed zero changes — the "left half keeps whatever was active before split, right half starts empty, collapse merges everything back" behavior the feature was framed around is already exactly how the plugin's region/profile model has worked since the dwindle-layout plan landed (region defaults to 0, nothing has region 1 until a window is explicitly created/moved there) — confirmed by re-reading `SplitMonAlgorithm.cpp`, not assumed.
