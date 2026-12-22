import QtQuick
import QtQuick.Shapes
import "MuscleIconPaths.js" as IconPaths

// Live-recolourable dumbbell mark from Assets/icon.svg. The SVG uses a fixed
// fill, so the paths are rendered through QtQuick.Shapes instead of Image.
Item {
  id: root

  implicitWidth: 24
  implicitHeight: 24
  property color color: "#1C274C"

  Shape {
    preferredRendererType: Shape.CurveRenderer
    width: 24
    height: 24
    anchors.centerIn: parent
    scale: Math.min(root.width / width, root.height / height)
    transformOrigin: Item.Center

    ShapePath {
      strokeColor: "transparent"
      strokeWidth: 0
      fillRule: ShapePath.WindingFill
      fillColor: root.color
      PathSvg { path: IconPaths.path0 }
    }

    ShapePath {
      strokeColor: "transparent"
      strokeWidth: 0
      fillRule: ShapePath.WindingFill
      fillColor: root.color
      PathSvg { path: IconPaths.path1 }
    }
  }
}
