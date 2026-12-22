import QtQuick
import QtQuick.Shapes
import "BodyMapPaths.js" as BodyPaths

// The anatomical artwork is split into four filled zones. The original SVG's
// black silhouette is the line layer underneath; each zone overlays it with a
// palette colour, and the cut-out muscle lines reveal the line layer again.
Item {
  id: root

  implicitWidth: 324
  implicitHeight: 600

  property string activeCategory: ""
  property int upperCount: 0
  property int lowerCount: 0
  property int coreCount: 0
  property int cardioCount: 0

  property color lineColor: "#100A1B"
  property color inactiveColor: "#2C1E42"
  property color upperColor: "#6FBF5A"
  property color coreColor: "#F0C24E"
  property color lowerColor: "#6B8FE0"
  property color cardioColor: "#D9534A"

  readonly property bool upperActive: activeCategory === "Upper Body"
  readonly property bool lowerActive: activeCategory === "Lower Body"
  readonly property bool coreActive: activeCategory === "Core"
  readonly property bool cardioActive: activeCategory === "Cardio"

  property real cardioPulse: 0.35
  SequentialAnimation on cardioPulse {
    running: root.cardioActive || root.cardioCount > 0
    loops: Animation.Infinite
    NumberAnimation {
      from: 0.35
      to: 1.0
      duration: 850
      easing.type: Easing.InOutSine
    }
    NumberAnimation {
      from: 1.0
      to: 0.35
      duration: 850
      easing.type: Easing.InOutSine
    }
  }

  function mix(base, tint, amount) {
    var t = Math.max(0, Math.min(1, amount))
    return Qt.rgba(
      base.r + (tint.r - base.r) * t,
      base.g + (tint.g - base.g) * t,
      base.b + (tint.b - base.b) * t,
      1.0
    )
  }

  readonly property color upperFill: mix(inactiveColor, upperColor,
    upperActive ? 1.0 : Math.min(upperCount / 45.0, 0.75))
  readonly property color lowerFill: mix(inactiveColor, lowerColor,
    lowerActive ? 1.0 : Math.min(lowerCount / 60.0, 0.75))
  readonly property color coreFill: mix(inactiveColor, coreColor,
    coreActive ? 1.0 : Math.min(coreCount / 60.0, 0.75))

  Item {
    id: artwork
    width: 324
    height: 600
    anchors.centerIn: parent
    scale: Math.min(root.width / width, root.height / height)
    transformOrigin: Item.Center

    Shape {
      anchors.fill: parent

      // Filled silhouette underneath. Zone fills leave the drawn muscle
      // lines visible because their paths contain even-odd cut-outs.
      ShapePath {
        fillRule: ShapePath.WindingFill
        strokeColor: "transparent"
        strokeWidth: 0
        fillColor: root.lineColor
        PathSvg { path: BodyPaths.base }
      }

      ShapePath {
        fillRule: ShapePath.WindingFill
        strokeColor: "transparent"
        strokeWidth: 0
        fillColor: root.upperFill
        PathSvg { path: BodyPaths.upper }
      }

      ShapePath {
        fillRule: ShapePath.WindingFill
        strokeColor: "transparent"
        strokeWidth: 0
        fillColor: root.coreFill
        PathSvg { path: BodyPaths.core }
      }

      ShapePath {
        fillRule: ShapePath.WindingFill
        strokeColor: "transparent"
        strokeWidth: 0
        fillColor: root.lowerFill
        PathSvg { path: BodyPaths.lower }
      }
    }

    // Cardio is represented by a heartbeat over the chest rather than a fifth
    // body region, so it can pulse independently of the three strength zones.
    Shape {
      anchors.fill: parent
      opacity: root.cardioActive ? root.cardioPulse : (root.cardioCount > 0 ? 0.35 : 0)

      ShapePath {
        fillRule: ShapePath.WindingFill
        strokeColor: "transparent"
        strokeWidth: 0
        fillColor: root.cardioColor
        PathSvg { path: BodyPaths.heart }
      }
    }
  }
}
