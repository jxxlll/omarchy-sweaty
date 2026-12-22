pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.Commons as Commons

ColumnLayout {
  id: root

  required property var store
  required property var palette
  required property var strings

  property string rangeMode: "weekly" // "weekly" | "monthly"
  spacing: Commons.Style.space(10)

  readonly property var dayEntries: {
    var _rev = store.historyRevision
    return store.progressForDays(rangeMode === "weekly" ? 7 : 30)
  }

  readonly property var summary: {
    var list = dayEntries || []
    var sets = 0
    var reps = 0
    var active = 0
    var maxReps = 1
    for (var i = 0; i < list.length; i++) {
      var d = list[i]
      sets += d.sets
      reps += d.reps
      if (d.sets > 0) active++
      if (d.reps > maxReps) maxReps = d.reps
    }
    return { sets: sets, reps: reps, activeDays: active, maxReps: maxReps }
  }

  // Range toggle + Streak pills
  RowLayout {
    Layout.fillWidth: true
    spacing: Commons.Style.space(6)

    Repeater {
      model: [
        { id: "weekly", label: root.strings.t("progress.weekly") },
        { id: "monthly", label: root.strings.t("progress.monthly") }
      ]
      delegate: Rectangle {
        required property var modelData
        readonly property bool selected: root.rangeMode === modelData.id
        implicitWidth: rangeLbl.implicitWidth + Commons.Style.space(14)
        implicitHeight: Commons.Style.space(26)
        radius: Commons.Style.cornerRadius
        color: selected ? root.palette.accent : (rangeMouse.containsMouse ? root.palette.controlHoverFill : root.palette.controlFill)
        border.color: selected ? root.palette.accent : root.palette.controlBorder
        border.width: 1

        SweatyText {
          id: rangeLbl
          anchors.centerIn: parent
          fontFamily: root.palette.fontFamily
          text: modelData.label
          font.pixelSize: Commons.Style.font.caption
          font.weight: Font.Medium
          color: selected ? root.palette.accentForeground : root.palette.foreground
        }

        MouseArea {
          id: rangeMouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          onClicked: root.rangeMode = modelData.id
        }
      }
    }

    Item { Layout.fillWidth: true }

    SweatyText {
      fontFamily: root.palette.fontFamily
      text: root.strings.t("progress.currentStreak") + ": " + root.strings.tn("progress.days", root.store.currentStreak).arg(Commons.I18n.formatNumber(root.store.currentStreak))
      font.pixelSize: Commons.Style.font.caption
      color: root.palette.accent
      font.weight: Font.DemiBold
    }
  }

  // Summary cards
  RowLayout {
    Layout.fillWidth: true
    spacing: Commons.Style.space(8)

    Repeater {
      model: [
        { title: root.strings.t("progress.totalReps"), val: Commons.I18n.formatNumber(root.summary.reps) },
        { title: root.strings.t("progress.totalSets"), val: Commons.I18n.formatNumber(root.summary.sets) },
        { title: root.strings.t("progress.activeDays"), val: Commons.I18n.formatNumber(root.summary.activeDays) },
        { title: root.strings.t("progress.bestStreak"), val: Commons.I18n.formatNumber(root.store.bestStreak) }
      ]
      delegate: Rectangle {
        required property var modelData
        Layout.fillWidth: true
        implicitHeight: Commons.Style.space(52)
        radius: Commons.Style.cornerRadius
        color: root.palette.controlFill
        border.color: root.palette.controlBorder
        border.width: 1

        ColumnLayout {
          anchors.fill: parent
          anchors.margins: Commons.Style.space(6)
          spacing: 2

          MicroLabel {
            fontFamily: root.palette.fontFamily
            text: modelData.title
            labelSize: Commons.Style.font.caption
            color: root.palette.muted
            elide: Text.ElideRight
            Layout.fillWidth: true
          }
          SweatyText {
            fontFamily: root.palette.fontFamily
            text: modelData.val
            font.pixelSize: Commons.Style.font.heading
            font.weight: Font.Bold
            color: root.palette.brightForeground
          }
        }
      }
    }
  }

  // Activity bar chart
  Rectangle {
    Layout.fillWidth: true
    Layout.fillHeight: true
    radius: Commons.Style.cornerRadius
    color: root.palette.controlFill
    border.color: root.palette.controlBorder
    border.width: 1

    RowLayout {
      anchors.fill: parent
      anchors.margins: Commons.Style.space(10)
      spacing: root.rangeMode === "weekly" ? Commons.Style.space(8) : Commons.Style.space(2)

      Repeater {
        model: root.dayEntries
        delegate: Item {
          required property var modelData
          required property int index
          Layout.fillWidth: true
          Layout.fillHeight: true

          readonly property real ratio: Math.min(1, modelData.reps / Math.max(1, root.summary.maxReps))

          ColumnLayout {
            anchors.fill: parent
            spacing: Commons.Style.space(4)

            Item {
              Layout.fillWidth: true
              Layout.fillHeight: true

              Rectangle {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width
                height: modelData.reps > 0 ? Math.max(Commons.Style.space(4), Math.round(parent.height * ratio)) : Commons.Style.space(2)
                radius: Commons.Style.space(2)
                color: modelData.reps > 0 ? root.palette.accent : root.palette.border
              }
            }

            SweatyText {
              visible: root.rangeMode === "weekly" || (index % 7 === 0) || (index === root.dayEntries.length - 1)
              fontFamily: root.palette.fontFamily
              text: modelData.label
              font.pixelSize: Commons.Style.font.caption
              color: root.palette.muted
              horizontalAlignment: Text.AlignHCenter
              Layout.fillWidth: true
            }
          }
        }
      }
    }
  }
}
