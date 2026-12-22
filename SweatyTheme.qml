import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons

// The shell's Commons.Color only exposes its foundational roles. Sweaty needs
// the full Omarchy palette, so this small reader watches colors.toml directly.
QtObject {
  id: root

  readonly property string home: Quickshell.env("HOME") || "/"
  readonly property string stateHome: {
    var xdg = Quickshell.env("XDG_STATE_HOME")
    return (xdg && xdg.length > 0) ? xdg : (root.home + "/.local/state")
  }
  readonly property string configHome: {
    var xdg = Quickshell.env("XDG_CONFIG_HOME")
    return (xdg && xdg.length > 0) ? xdg : (root.home + "/.config")
  }
  readonly property string colorsPath: root.stateHome + "/omarchy/current/theme/colors.toml"
  readonly property string shellPath: root.stateHome + "/omarchy/current/theme/shell.toml"
  readonly property string userShellPath: root.configHome + "/omarchy/shell.toml"

  property var values: ({})
  property bool loaded: false

  readonly property color accent: role("accent", "#78824b")
  readonly property color selection: role("selection", "#383838")
  readonly property color muted: role("muted", "#777777")

  readonly property color background: role("background", "#222222")
  readonly property color darkBackground: role("dark_background", "#1a1a1a")
  readonly property color darkerBackground: role("darker_background", "#141414")
  readonly property color lighterBackground: role("lighter_background", "#2c2c2c")

  readonly property color foreground: role("foreground", "#e0e0e0")
  readonly property color darkForeground: role("dark_foreground", "#888888")
  readonly property color lightForeground: role("light_foreground", "#eeeeee")
  readonly property color brightForeground: role("bright_foreground", "#ffffff")

  readonly property color red: role("red", "#d9534f")
  readonly property color yellow: role("yellow", "#b36d43")
  readonly property color orange: role("orange", "#8d6242")
  readonly property color green: role("green", "#5f875f")
  readonly property color cyan: role("cyan", "#5f8787")
  readonly property color blue: role("blue", "#78824b")
  readonly property color magenta: role("magenta", "#875f87")
  readonly property color brown: role("brown", "#7a4b3a")

  readonly property color brightRed: role("bright_red", "#f07a62")
  readonly property color brightYellow: role("bright_yellow", "#fad878")
  readonly property color brightGreen: role("bright_green", "#97dc7a")
  readonly property color brightCyan: role("bright_cyan", "#6ad6c9")
  readonly property color brightBlue: role("bright_blue", "#93b1f5")
  readonly property color brightMagenta: role("bright_magenta", "#c7a0ee")

  readonly property bool darkMode: role("mode", "dark") !== "light"
  readonly property color accentForeground: luminance(accent) > 0.179 ? "#000000" : "#FFFFFF"

  // Unified muscle category colors
  readonly property color upperColor: green
  readonly property color lowerColor: blue
  readonly property color coreColor: yellow
  readonly property color cardioColor: orange

  // Semantic roles shared with the main window. Colors and control states come
  // from the shell's own singletons, so the popout follows the same menu and
  // control treatment as every other Omarchy surface.
  readonly property string fontFamily: Commons.Style.font.family
  readonly property color surface: Commons.Color.menu.background
  readonly property color surfaceElevated: mixColor(background, foreground, 0.08)
  readonly property color surfaceSelected: Commons.Color.menu.selectedBackground
  readonly property color border: Commons.Color.menu.border
  readonly property color borderActive: Commons.Color.accent

  readonly property color controlFill: Commons.Style.normalFill
  readonly property color controlHoverFill: Commons.Style.hoverFill
  readonly property color controlSelectedFill: Commons.Style.selectedFill
  readonly property color controlPressedFill: Commons.Style.pressedFill
  readonly property color controlFocusFill: Commons.Style.focusFillColor
  readonly property color controlBorder: Commons.Style.normalBorderColor
  readonly property color controlHoverBorder: Commons.Style.hoverBorderColor
  readonly property color controlSelectedBorder: Commons.Style.selectedBorderColor
  readonly property color controlFocusBorder: Commons.Style.focusBorderColor
  readonly property int controlBorderWidth: Commons.Style.normalBorderWidth !== undefined ? Commons.Style.normalBorderWidth : 1

  function mixColor(base, tint, amount) {
    var t = Math.max(0, Math.min(1, amount))
    return Qt.rgba(
      base.r + (tint.r - base.r) * t,
      base.g + (tint.g - base.g) * t,
      base.b + (tint.b - base.b) * t,
      1.0
    )
  }

  function role(key, fallback) {
    var value = root.values ? root.values[key] : ""
    return (typeof value === "string" && value.length > 0) ? value : fallback
  }

  function luminance(color) {
    var c = String(color).replace("#", "")
    if (c.length !== 6) return 0.5
    var r = parseInt(c.substring(0, 2), 16) / 255
    var g = parseInt(c.substring(2, 4), 16) / 255
    var b = parseInt(c.substring(4, 6), 16) / 255
    r = r <= 0.04045 ? r / 12.92 : Math.pow((r + 0.055) / 1.055, 2.4)
    g = g <= 0.04045 ? g / 12.92 : Math.pow((g + 0.055) / 1.055, 2.4)
    b = b <= 0.04045 ? b / 12.92 : Math.pow((g + 0.055) / 1.055, 2.4)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b
  }

  function parse(raw) {
    var result = {}
    if (!raw) {
      root.values = result
      root.loaded = true
      return
    }
    var re = /^\s*([A-Za-z0-9_]+)\s*=\s*["']([^"']+)["']/gm
    var match
    while ((match = re.exec(raw)) !== null) {
      result[match[1]] = match[2]
    }
    root.values = result
    root.loaded = true
  }

  property FileView colorsFile: FileView {
    id: colorsFile
    path: root.colorsPath
    watchChanges: true
    printErrors: false
    onLoaded: root.parse(text())
    onFileChanged: reload()
    onLoadFailed: root.parse("")
  }

  property FileView shellFile: FileView {
    id: shellFile
    path: root.shellPath
    watchChanges: true
    printErrors: false
    onFileChanged: colorsFile.reload()
  }

  // FileView handles theme switches. This slow fallback also catches atomic
  // file replacement or a symlink retarget that does not emit a file change.
  property Timer refreshTimer: Timer {
    interval: 3000
    running: true
    repeat: true
    onTriggered: {
      colorsFile.reload()
      shellFile.reload()
    }
  }
}
