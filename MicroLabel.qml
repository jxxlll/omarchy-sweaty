import QtQuick

// Small uppercase label used for section headers, status pills, badges, and
// shortcut keys. Letter spacing is expressed in pixels because QML's
// font.letterSpacing does not accept em units.
SweatyText {
    id: root

    property int labelSize: 11

    font.pixelSize: root.labelSize
    font.weight: Font.Medium
    font.capitalization: Font.AllUppercase
    font.letterSpacing: root.labelSize * 0.06
}
