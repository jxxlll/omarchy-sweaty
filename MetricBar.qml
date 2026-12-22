import QtQuick
import QtQuick.Layouts

// Flat progress bar shared by the main window and the bar popout. The caller
// supplies the palette object and font tokens so the component stays usable
// outside the Omarchy shell.
ColumnLayout {
    id: root

    property var paletteSource: null
    property color barColor: root.paletteSource ? root.paletteSource.accent : "#78824b"
    property color trackColor: root.paletteSource
                               ? (root.paletteSource.surfaceElevated !== undefined ? root.paletteSource.surfaceElevated : root.paletteSource.selection)
                               : "#222222"
    property color trackBorderColor: root.paletteSource
                                     ? (root.paletteSource.controlBorder !== undefined ? root.paletteSource.controlBorder : root.paletteSource.darkForeground)
                                     : "#383838"
    property color textColor: root.paletteSource ? root.paletteSource.foreground : "#e0e0e0"
    property color valueColor: root.barColor

    property string title: ""
    property int value: 0
    property string unit: "reps"
    property int target: 100
    property int barHeight: 4
    property int labelSize: 11
    property int valueSize: 11
    property int barSpacing: 2
    property string fontFamily: (typeof sweatyTheme !== "undefined" && sweatyTheme)
                                ? sweatyTheme.resolvedFontFamily
                                : "monospace"
    property bool showValue: true
    property bool showBorder: true

    Layout.fillWidth: true
    spacing: root.barSpacing

    RowLayout {
        Layout.fillWidth: true
        spacing: root.barSpacing

        SweatyText {
            text: root.title
            fontFamily: root.fontFamily
            font.pixelSize: root.labelSize
            font.weight: Font.Medium
            color: root.textColor
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        SweatyText {
            visible: root.showValue
            text: root.value + " " + root.unit
            fontFamily: root.fontFamily
            font.pixelSize: root.valueSize
            font.weight: Font.DemiBold
            color: root.valueColor
        }
    }

    Rectangle {
        Layout.fillWidth: true
        implicitHeight: root.barHeight
        radius: Math.min(2, root.barHeight / 2)
        color: root.trackColor
        border.color: root.trackBorderColor
        border.width: root.showBorder ? 1 : 0
        clip: true

    }
}
