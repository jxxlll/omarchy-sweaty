pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.Commons as Commons

ColumnLayout {
  id: root

  required property var store
  required property var palette
  required property var strings

  property int draftInterval: store.intervalMinutes
  property int draftUpper: store.upperTarget
  property int draftLower: store.lowerTarget
  property int draftCore: store.coreTarget
  property int draftCardio: store.cardioTarget
  property bool draftAutoPause: store.autoPauseAtZero
  property bool draftNotif: store.notificationsEnabled
  property bool draftSound: store.soundEnabled
  property bool savedBanner: false
  property bool confirmReset: false

  spacing: Commons.Style.space(8)

  function syncDrafts() {
    draftInterval = store.intervalMinutes
    draftUpper = store.upperTarget
    draftLower = store.lowerTarget
    draftCore = store.coreTarget
    draftCardio = store.cardioTarget
    draftAutoPause = store.autoPauseAtZero
    draftNotif = store.notificationsEnabled
    draftSound = store.soundEnabled
  }

  Component.onCompleted: syncDrafts()

  Timer {
    id: savedTimer
    interval: 1800
    onTriggered: root.savedBanner = false
  }

  Timer {
    id: resetTimer
    interval: 3500
    onTriggered: root.confirmReset = false
  }

  // Interval stepper
  Rectangle {
    Layout.fillWidth: true
    implicitHeight: Commons.Style.space(40)
    radius: Commons.Style.cornerRadius
    color: root.palette.controlFill
    border.color: root.palette.controlBorder
    border.width: 1

    RowLayout {
      anchors.fill: parent
      anchors.leftMargin: Commons.Style.space(10)
      anchors.rightMargin: Commons.Style.space(10)
      spacing: Commons.Style.space(6)

      SweatyText {
        fontFamily: root.palette.fontFamily
        text: root.strings.t("settings.interval")
        font.pixelSize: Commons.Style.font.bodySmall
        color: root.palette.foreground
        elide: Text.ElideRight
        Layout.fillWidth: true
      }

      Rectangle {
        implicitWidth: Commons.Style.space(26)
        implicitHeight: Commons.Style.space(24)
        radius: Commons.Style.cornerRadius
        color: minusArea.containsMouse ? root.palette.controlHoverFill : root.palette.surface
        border.color: root.palette.controlBorder
        border.width: 1
        SweatyText { anchors.centerIn: parent; fontFamily: root.palette.fontFamily; text: "-"; color: root.palette.foreground }
        MouseArea {
          id: minusArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
          onClicked: root.draftInterval = Math.max(1, root.draftInterval - 5)
        }
      }

      SweatyText {
        fontFamily: root.palette.fontFamily
        text: Commons.I18n.formatNumber(root.draftInterval)
        font.pixelSize: Commons.Style.font.body
        font.weight: Font.Bold
        color: root.palette.accent
        horizontalAlignment: Text.AlignHCenter
        Layout.preferredWidth: Commons.Style.space(32)
      }

      Rectangle {
        implicitWidth: Commons.Style.space(26)
        implicitHeight: Commons.Style.space(24)
        radius: Commons.Style.cornerRadius
        color: plusArea.containsMouse ? root.palette.controlHoverFill : root.palette.surface
        border.color: root.palette.controlBorder
        border.width: 1
        SweatyText { anchors.centerIn: parent; fontFamily: root.palette.fontFamily; text: "+"; color: root.palette.foreground }
        MouseArea {
          id: plusArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
          onClicked: root.draftInterval = Math.min(240, root.draftInterval + 5)
        }
      }
    }
  }

  // Behavior toggles
  Repeater {
    model: [
      { key: "autoPause", label: root.strings.t("settings.autoPause"), val: root.draftAutoPause },
      { key: "notif", label: root.strings.t("settings.notifications"), val: root.draftNotif },
      { key: "sound", label: root.strings.t("settings.sound"), val: root.draftSound }
    ]
    delegate: Rectangle {
      required property var modelData
      Layout.fillWidth: true
      implicitHeight: Commons.Style.space(34)
      radius: Commons.Style.cornerRadius
      color: toggleMouse.containsMouse ? root.palette.controlHoverFill : root.palette.controlFill
      border.color: root.palette.controlBorder
      border.width: 1

      RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Commons.Style.space(10)
        anchors.rightMargin: Commons.Style.space(10)
        spacing: Commons.Style.space(8)

        SweatyText {
          fontFamily: root.palette.fontFamily
          text: modelData.label
          font.pixelSize: Commons.Style.font.bodySmall
          color: root.palette.foreground
          elide: Text.ElideRight
          Layout.fillWidth: true
        }

        Rectangle {
          implicitWidth: Commons.Style.space(20)
          implicitHeight: Commons.Style.space(20)
          radius: Commons.Style.space(4)
          color: modelData.val ? root.palette.accent : root.palette.surface
          border.color: modelData.val ? root.palette.accent : root.palette.controlBorder
          border.width: 1

          SweatyText {
            anchors.centerIn: parent
            fontFamily: root.palette.fontFamily
            text: modelData.val ? "✓" : ""
            font.pixelSize: Commons.Style.font.caption
            font.weight: Font.Bold
            color: root.palette.accentForeground
          }
        }
      }

      MouseArea {
        id: toggleMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
          if (modelData.key === "autoPause") root.draftAutoPause = !root.draftAutoPause
          else if (modelData.key === "notif") root.draftNotif = !root.draftNotif
          else if (modelData.key === "sound") root.draftSound = !root.draftSound
        }
      }
    }
  }

  Item { Layout.fillHeight: true }

  // Save & Reset actions
  RowLayout {
    Layout.fillWidth: true
    spacing: Commons.Style.space(8)

    Rectangle {
      Layout.fillWidth: true
      implicitHeight: Commons.Style.space(34)
      radius: Commons.Style.cornerRadius
      color: saveMouse.containsMouse ? Qt.lighter(root.palette.accent, 1.1) : root.palette.accent

      SweatyText {
        anchors.centerIn: parent
        fontFamily: root.palette.fontFamily
        text: root.savedBanner ? root.strings.t("settings.saved") : root.strings.t("settings.save")
        font.pixelSize: Commons.Style.font.bodySmall
        font.weight: Font.DemiBold
        color: root.palette.accentForeground
      }

      MouseArea {
        id: saveMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
          root.store.updateSettings(
            root.draftInterval,
            root.draftUpper,
            root.draftLower,
            root.draftCore,
            root.draftCardio,
            root.draftAutoPause,
            root.draftNotif,
            root.draftSound
          )
          root.savedBanner = true
          savedTimer.restart()
        }
      }
    }

    Rectangle {
      implicitWidth: resetLbl.implicitWidth + Commons.Style.space(18)
      implicitHeight: Commons.Style.space(34)
      radius: Commons.Style.cornerRadius
      color: root.confirmReset ? root.palette.red : (resetMouse.containsMouse ? root.palette.controlHoverFill : root.palette.controlFill)
      border.color: root.confirmReset ? root.palette.brightRed : root.palette.controlBorder
      border.width: 1

      SweatyText {
        id: resetLbl
        anchors.centerIn: parent
        fontFamily: root.palette.fontFamily
        text: root.confirmReset ? root.strings.t("settings.resetConfirm") : root.strings.t("settings.reset")
        font.pixelSize: Commons.Style.font.caption
        font.weight: Font.Medium
        color: root.confirmReset ? root.palette.brightForeground : root.palette.foreground
      }

      MouseArea {
        id: resetMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
          if (!root.confirmReset) {
            root.confirmReset = true
            resetTimer.restart()
          } else {
            root.confirmReset = false
            root.store.resetAllStats()
          }
        }
      }
    }
  }
}
