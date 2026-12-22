pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.Commons as Commons

ColumnLayout {
  id: root

  required property var store
  required property var palette
  required property var strings

  spacing: Commons.Style.space(10)

  MicroLabel {
    fontFamily: root.palette.fontFamily
    text: root.strings.t("presets.title")
    labelSize: Commons.Style.font.caption
    color: root.palette.muted
  }

  ListView {
    Layout.fillWidth: true
    Layout.fillHeight: true
    spacing: Commons.Style.space(8)
    clip: true
    model: root.store.presets

    delegate: Rectangle {
      id: card
      required property var modelData
      readonly property bool active: modelData.id === root.store.activePresetId
      readonly property int exCount: Array.isArray(modelData.exercises) ? modelData.exercises.length : 0

      width: ListView.view.width
      implicitHeight: cardCol.implicitHeight + Commons.Style.space(16)
      radius: Commons.Style.cornerRadius
      color: active ? root.palette.controlHoverFill : (cardMouse.containsMouse ? root.palette.controlHoverFill : root.palette.controlFill)
      border.color: active ? root.palette.accent : root.palette.controlBorder
      border.width: 1

      ColumnLayout {
        id: cardCol
        anchors.fill: parent
        anchors.margins: Commons.Style.space(10)
        spacing: Commons.Style.space(4)

        RowLayout {
          Layout.fillWidth: true
          spacing: Commons.Style.space(6)

          SweatyText {
            fontFamily: root.palette.fontFamily
            text: modelData.name || ""
            font.pixelSize: Commons.Style.font.heading
            font.weight: Font.DemiBold
            color: root.palette.brightForeground
            elide: Text.ElideRight
            Layout.fillWidth: true
          }

          Rectangle {
            visible: card.active
            height: Commons.Style.space(20)
            width: activeLbl.implicitWidth + Commons.Style.space(12)
            radius: Commons.Style.cornerRadius
            color: root.palette.accent

            SweatyText {
              id: activeLbl
              anchors.centerIn: parent
              fontFamily: root.palette.fontFamily
              text: root.strings.t("presets.active")
              font.pixelSize: Commons.Style.font.caption
              font.weight: Font.DemiBold
              color: root.palette.accentForeground
            }
          }
        }

        SweatyText {
          fontFamily: root.palette.fontFamily
          text: modelData.description || ""
          font.pixelSize: Commons.Style.font.bodySmall
          color: root.palette.muted
          wrapMode: Text.WordWrap
          Layout.fillWidth: true
        }

        SweatyText {
          fontFamily: root.palette.fontFamily
          text: root.strings.tn("presets.exercises", card.exCount).arg(Commons.I18n.formatNumber(card.exCount))
          font.pixelSize: Commons.Style.font.caption
          color: root.palette.accent
        }
      }

      MouseArea {
        id: cardMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.store.selectPreset(modelData.id)
      }
    }
  }
}
