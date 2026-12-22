pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons as Commons
import qs.Ui as Ui

Ui.BarWidget {
  id: root
  moduleName: "jul.sweaty"
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  SweatyTheme { id: palette }
  readonly property var paletteRef: palette
  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  property string activeTab: "today" // "today" | "progress" | "presets" | "settings"

  SweatyStore {
    id: store
    bar: root.bar
  }

  readonly property bool workoutDue: store.workoutDue
  readonly property string displayTime: store.displayTime
  readonly property string nextExercise: store.nextExercise
  readonly property string nextCategory: store.nextCategory
  readonly property int targetAmount: store.targetAmount
  readonly property string unit: store.unit
  readonly property string targetMuscles: store.targetMuscles
  readonly property int totalSetsToday: store.totalSetsToday
  readonly property int totalRepsToday: store.totalRepsToday

  readonly property string hoverTooltipText: {
    var title = strings.t("tooltip.header").arg(root.nextExercise).arg(Commons.I18n.formatNumber(root.targetAmount)).arg(root.unit)
    var details = "\n• " + strings.t("tooltip.focus").arg(root.nextCategory).arg(root.targetMuscles)
    var timer = "\n• " + strings.t("tooltip.next").arg(root.displayTime) + (root.workoutDue ? (" " + strings.t("tooltip.dueTag")) : "")
    var st = "\n• " + strings.t("tooltip.today").arg(Commons.I18n.formatNumber(root.totalSetsToday)).arg(Commons.I18n.formatNumber(root.totalRepsToday))
    var hint = "\n\n" + strings.t("tooltip.hint")
    return title + details + timer + st + hint
  }

  property bool panelOpen: false
  function togglePanel() { panelOpen = !panelOpen }

// Expose popout contract for the bar
readonly property bool opened: panelOpen
function open() { panelOpen = true }
function close() { panelOpen = false }
function closeForPopoutSwitch() { panelOpen = false }
  function openPanel() { panelOpen = true }
  function closePanel() { panelOpen = false }

  // The Bar Icon: dumbbell mark from Assets/icon.svg, recoloured live.
  Ui.BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    slotSize: Commons.Style.bar.iconSlot
    hasVisualContent: true
    foreground: root.workoutDue ? palette.red : palette.foreground
    tooltipText: root.hoverTooltipText
    iconComponent: Component {
      MuscleIcon { color: root.workoutDue ? palette.brightRed : palette.foreground }
    }

    onPressed: function(buttonCode) {
      if (buttonCode === Qt.RightButton || buttonCode === Qt.MiddleButton) {
        store.toggleTimer()
      } else {
        root.togglePanel()
      }
    }
  }

  // The Interactive Popout Panel
  Ui.KeyboardPanel {
    id: panel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.panelOpen
    contentWidth: panel.fittedContentWidth(Commons.Style.space(410))
    contentHeight: panel.fittedContentHeight(Commons.Style.space(540))

    content: Rectangle {
      anchors.fill: parent
      radius: Commons.Style.cornerRadius
      color: palette.surface
      clip: true
      border.color: root.workoutDue ? palette.brightRed : palette.border
      border.width: 1

      ColumnLayout {
        anchors.fill: parent
        anchors.margins: Commons.Style.space(16)
        spacing: Commons.Style.space(12)

        // 1. Timer & Header
        RowLayout {
          Layout.fillWidth: true
          spacing: Commons.Style.space(8)

          MuscleIcon {
            width: Commons.Style.space(24)
            height: Commons.Style.space(24)
            color: root.workoutDue ? palette.brightRed : palette.foreground
          }

          ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            MicroLabel {
              fontFamily: palette.fontFamily
              text: root.workoutDue ? strings.t("timer.due") : (store.timerRunning ? strings.t("timer.nextIn") : strings.t("timer.paused"))
              labelSize: Commons.Style.font.bodySmall
              color: root.workoutDue ? palette.brightRed : palette.muted
              elide: Text.ElideRight
              Layout.fillWidth: true
            }
            SweatyText {
              fontFamily: palette.fontFamily
              text: root.displayTime
              font.pixelSize: Commons.Style.font.displayLarge
              font.weight: Font.Bold
              color: root.workoutDue ? palette.brightRed : palette.accent
            }
          }

          Item { Layout.fillWidth: true }

          Rectangle {
            implicitWidth: openAppText.implicitWidth + Commons.Style.space(16) + 2
              clip: true
            implicitHeight: Commons.Style.spacing.controlHeight
            radius: Commons.Style.cornerRadius
            color: openAppArea.containsMouse ? palette.controlHoverFill : palette.controlFill
            border.color: openAppArea.containsMouse ? palette.controlHoverBorder : palette.controlBorder
            border.width: 1

            SweatyText {
              fontFamily: palette.fontFamily
              id: openAppText
              anchors.centerIn: parent
              text: store.timerRunning ? strings.t("timer.pause") : strings.t("timer.resume")
              font.pixelSize: Commons.Style.font.bodySmall
              font.weight: Font.Medium
              color: palette.foreground
            }

            MouseArea {
              id: openAppArea
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: store.toggleTimer()
            }
          }
        }

        // Tab Bar
        RowLayout {
          Layout.fillWidth: true
          spacing: Commons.Style.space(6)

          Repeater {
            model: [
              { id: "today", label: strings.t("tab.today") },
              { id: "progress", label: strings.t("tab.progress") },
              { id: "presets", label: strings.t("tab.presets") },
              { id: "settings", label: strings.t("tab.settings") }
            ]
            delegate: Rectangle {
              required property var modelData
              readonly property bool selected: root.activeTab === modelData.id
              Layout.fillWidth: true
              implicitHeight: Commons.Style.space(28)
              radius: Commons.Style.cornerRadius
              color: selected ? palette.accent : (tabMouse.containsMouse ? palette.controlHoverFill : palette.controlFill)
              border.color: selected ? palette.accent : palette.controlBorder
              border.width: 1

              SweatyText {
                anchors.centerIn: parent
                fontFamily: palette.fontFamily
                text: modelData.label
                font.pixelSize: Commons.Style.font.caption
                font.weight: Font.DemiBold
                color: selected ? palette.accentForeground : palette.foreground
              }

              MouseArea {
                id: tabMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.activeTab = modelData.id
              }
            }
          }
        }

        // Tab Content
        StackLayout {
          Layout.fillWidth: true
          Layout.fillHeight: true
          currentIndex: root.activeTab === "today" ? 0
                      : (root.activeTab === "progress" ? 1
                      : (root.activeTab === "presets" ? 2 : 3))

          // Tab 0: Today
          ColumnLayout {
            spacing: Commons.Style.space(12)

        // 2. Next Workout Session Details Box
        Rectangle {
          Layout.fillWidth: true
          height: Commons.Style.space(60)
          radius: Commons.Style.cornerRadius
          color: palette.controlFill
          border.color: palette.controlBorder
          border.width: 1

          ColumnLayout {
            anchors.fill: parent
            anchors.margins: Commons.Style.space(8)
            spacing: 2

            RowLayout {
              Layout.fillWidth: true
              spacing: Commons.Style.space(8)

              SweatyText {
                fontFamily: palette.fontFamily
                text: root.nextExercise
                font.pixelSize: Commons.Style.font.heading
                font.weight: Font.DemiBold
                color: palette.brightForeground
                elide: Text.ElideRight
                Layout.fillWidth: true
              }

              Rectangle {
                height: Commons.Style.space(20)
                width: badgeText.implicitWidth + Commons.Style.space(12)
                radius: Commons.Style.cornerRadius
                color: palette.accent

                SweatyText {
                  fontFamily: palette.fontFamily
                  id: badgeText
                  anchors.centerIn: parent
                  text: root.targetAmount + " " + root.unit
                  font.pixelSize: Commons.Style.font.caption
                  font.weight: Font.DemiBold
                  color: palette.accentForeground
                }
              }
            }

            SweatyText {
              fontFamily: palette.fontFamily
              text: root.nextCategory + " · " + root.targetMuscles
              font.pixelSize: Commons.Style.font.bodySmall
              color: palette.muted
              elide: Text.ElideRight
              Layout.fillWidth: true
            }
          }
        }

        // 3. "Reps Completed!" Big Primary Button
        Rectangle {
          Layout.fillWidth: true
          implicitHeight: Commons.Style.space(40)
          radius: Commons.Style.cornerRadius
          color: repsArea.containsMouse
                 ? Qt.lighter(root.workoutDue ? palette.red : palette.accent, 1.12)
                 : (root.workoutDue ? palette.red : palette.accent)
          border.color: root.workoutDue ? palette.brightRed : palette.accent
          border.width: 1

          Row {
            spacing: Commons.Style.space(8)
            anchors.centerIn: parent

            SweatyText {
              fontFamily: palette.fontFamily
              text: "✓"
              font.pixelSize: Commons.Style.font.heading
              font.weight: Font.DemiBold
              color: root.workoutDue ? palette.brightForeground : palette.accentForeground
            }
            SweatyText {
              fontFamily: palette.fontFamily
              text: strings.t("workout.complete")
              font.pixelSize: Commons.Style.font.title
              font.weight: Font.DemiBold
              color: root.workoutDue ? palette.brightForeground : palette.accentForeground
            }
          }

          MouseArea {
            id: repsArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: store.completeCurrentWorkout()
          }
        }

        // 4. Literal Body Image & Stats Beside It
        Rectangle {
          Layout.fillWidth: true
          Layout.fillHeight: true
          radius: Commons.Style.cornerRadius
          color: palette.controlFill
          border.color: palette.controlBorder
          border.width: 1

          RowLayout {
            anchors.fill: parent
            anchors.margins: Commons.Style.space(8)
            spacing: Commons.Style.space(12)

            // Literal Anatomical Body Silhouette
            BodyMap {
              Layout.preferredWidth: 80
              Layout.fillHeight: true
              paletteSource: palette
              activeCategory: root.nextCategory
              upperCount: store.upperBodyReps
              lowerCount: store.lowerBodyReps
              coreCount: store.coreReps
              cardioCount: store.cardioReps
            }

            // Progress Bars & Stats Beside the Body
            ColumnLayout {
              Layout.fillWidth: true
              Layout.fillHeight: true
              spacing: Commons.Style.space(8)

              MetricBar {
                fontFamily: palette.fontFamily
                title: strings.t("category.upper")
                barColor: palette.green
                value: store.upperBodyReps
                unit: strings.t("unit.reps")
                target: store.upperTarget
                paletteSource: palette
                labelSize: Commons.Style.font.caption
                valueSize: Commons.Style.font.caption
                barHeight: Commons.Style.space(4)
              }

              MetricBar {
                fontFamily: palette.fontFamily
                title: strings.t("category.lower")
                barColor: palette.blue
                value: store.lowerBodyReps
                unit: strings.t("unit.reps")
                target: store.lowerTarget
                paletteSource: palette
                labelSize: Commons.Style.font.caption
                valueSize: Commons.Style.font.caption
                barHeight: Commons.Style.space(4)
              }

              MetricBar {
                fontFamily: palette.fontFamily
                title: strings.t("category.core")
                barColor: palette.yellow
                value: store.coreReps
                unit: strings.t("unit.core")
                target: store.coreTarget
                paletteSource: palette
                labelSize: Commons.Style.font.caption
                valueSize: Commons.Style.font.caption
                barHeight: Commons.Style.space(4)
              }

              MetricBar {
                fontFamily: palette.fontFamily
                title: strings.t("category.cardio")
                barColor: palette.orange
                value: store.cardioReps
                unit: strings.t("unit.reps")
                target: store.cardioTarget
                paletteSource: palette
                labelSize: Commons.Style.font.caption
                valueSize: Commons.Style.font.caption
                barHeight: Commons.Style.space(4)
              }
            }
          }
        }

        // 5. Quick Secondary Actions (Skip / Today Count)
        RowLayout {
          Layout.fillWidth: true
          spacing: Commons.Style.space(8)

          Rectangle {
            implicitWidth: 110
            implicitHeight: Commons.Style.spacing.controlHeight
            radius: Commons.Style.cornerRadius
            color: skipArea.containsMouse ? palette.controlHoverFill : palette.controlFill
            border.color: skipArea.containsMouse ? palette.controlHoverBorder : palette.controlBorder
            border.width: 1

            SweatyText {
              fontFamily: palette.fontFamily
              anchors.centerIn: parent
              text: strings.t("workout.skip")
              font.pixelSize: Commons.Style.font.bodySmall
              font.weight: Font.Medium
              color: palette.foreground
            }

            MouseArea {
              id: skipArea
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: store.skipExercise()
            }
          }

          SweatyText {
            fontFamily: palette.fontFamily
            text: strings.t("workout.todaySummary").arg(Commons.I18n.formatNumber(root.totalSetsToday)).arg(Commons.I18n.formatNumber(root.totalRepsToday))
            font.pixelSize: Commons.Style.font.bodySmall
            color: palette.muted
            elide: Text.ElideRight
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
          }
        }
          } // End Tab 0: Today

          ProgressTab {
            store: store
            palette: palette
            strings: strings
          }

          PresetsTab {
            store: store
            palette: palette
            strings: strings
          }

          SettingsTab {
            store: store
            palette: palette
            strings: strings
          }
        } // End StackLayout
      }
    }
  }
}
