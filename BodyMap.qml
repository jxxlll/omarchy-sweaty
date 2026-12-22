import QtQuick

// Small adapter so the app's C++ theme and the plugin's SweatyTheme object can
// both drive the same anatomy artwork. `palette` only needs the colour roles
// used below.
Item {
  id: root

  implicitWidth: 120
  implicitHeight: 220

  property var paletteSource: null
  property string activeCategory: ""
  property int upperCount: 0
  property int lowerCount: 0
  property int coreCount: 0
  property int cardioCount: 0

  BodyMapShape {
    anchors.fill: parent
    activeCategory: root.activeCategory
    upperCount: root.upperCount
    lowerCount: root.lowerCount
    coreCount: root.coreCount
    cardioCount: root.cardioCount
    lineColor: root.paletteSource && root.paletteSource.controlBorder !== undefined
               ? root.paletteSource.controlBorder
               : (root.paletteSource ? root.paletteSource.darkForeground : "#444444")
    inactiveColor: root.paletteSource && root.paletteSource.surfaceElevated !== undefined
                  ? root.paletteSource.surfaceElevated
                  : (root.paletteSource ? root.paletteSource.lighterBackground : "#2c2c2c")
    upperColor: root.paletteSource
                ? (root.paletteSource.upperColor !== undefined ? root.paletteSource.upperColor : root.paletteSource.green)
                : "#5f875f"
    coreColor: root.paletteSource
               ? (root.paletteSource.coreColor !== undefined ? root.paletteSource.coreColor : root.paletteSource.yellow)
               : "#b36d43"
    lowerColor: root.paletteSource
                ? (root.paletteSource.lowerColor !== undefined ? root.paletteSource.lowerColor : root.paletteSource.blue)
                : "#78824b"
    cardioColor: root.paletteSource
                 ? (root.paletteSource.cardioColor !== undefined ? root.paletteSource.cardioColor : root.paletteSource.orange)
                 : "#8d6242"
  }
}
