pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Caelestia.Config
import qs.components
import qs.services
import qs.utils
import qs.modules.bar.popouts as BarPopouts

// Mirrors BarWrapper.qml, but anchored to DP-3's real right edge (its
// content hugs the wrapper's *left* edge, the opposite of the real bar, so
// expanding grows leftward from the screen edge instead of rightward) and
// only ever shown while HyprSplitMon is genuinely showing DP-3's two
// independent halves — see services/HyprSplitMon.qml's splitActiveFor().
Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState
    required property BarPopouts.Wrapper popouts
    required property bool fullscreen

    readonly property HyprlandMonitor monitor: Hypr.monitorFor(screen)
    // Same excludedScreens check BarWrapper itself applies, so an excluded
    // DP-3 stays excluded consistently.
    readonly property bool disabled: Strings.testRegexList(Config.bar.excludedScreens, screen.name)
    readonly property bool relevant: !disabled && HyprSplitMon.splitActiveFor(monitor)

    readonly property int clampedWidth: Math.max(Config.border.minThickness, implicitWidth)
    readonly property int padding: Math.max(Tokens.padding.small, Config.border.thickness)
    readonly property int contentWidth: Tokens.sizes.bar.innerWidth + padding * 2
    readonly property int exclusiveZone: relevant && (Config.bar.persistent || screenState.bar) ? contentWidth : Config.border.thickness
    readonly property bool shouldBeVisible: relevant && !fullscreen && (Config.bar.persistent || screenState.bar || isHovered)
    property bool isHovered

    clip: true
    visible: relevant && width > Config.border.thickness
    implicitWidth: fullscreen || !relevant ? 0 : Config.border.thickness

    states: State {
        name: "visible"
        when: root.shouldBeVisible

        PropertyChanges {
            root.implicitWidth: root.contentWidth
        }
    }

    transitions: [
        Transition {
            from: ""
            to: "visible"

            Anim {
                target: root
                property: "implicitWidth"
            }
        },
        Transition {
            from: "visible"
            to: ""

            Anim {
                target: root
                property: "implicitWidth"
                type: Anim.Emphasized
            }
        }
    ]

    Loader {
        id: content

        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left

        active: root.shouldBeVisible

        sourceComponent: Dp3RightBar {
            width: root.contentWidth
            screen: root.screen
            popouts: root.popouts
            fullscreen: root.fullscreen
        }
    }
}
