import QtQuick

// Shared text primitive. The main window binds to the C++ theme's resolved
// fontconfig family through the `sweatyTheme` context property, so it follows
// `omarchy font set` live. The Omarchy bar popout sets `fontFamily` explicitly
// to `Commons.Style.font.family` because the shell does not expose that
// context property.
Text {
    id: root

    property string fontFamily: (typeof sweatyTheme !== "undefined" && sweatyTheme)
                               ? sweatyTheme.resolvedFontFamily
                               : "monospace"

    font.family: root.fontFamily
    textFormat: Text.PlainText
}
