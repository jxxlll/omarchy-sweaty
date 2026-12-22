pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Item {
  id: root

  // Optional bar reference for running shell commands via Omarchy's bar helper.
  property var bar: null

  readonly property string home: Quickshell.env("HOME") || "/home"
  readonly property string dataHome: Quickshell.env("XDG_DATA_HOME") || (home + "/.local/share")
  readonly property string configHome: Quickshell.env("XDG_CONFIG_HOME") || (home + "/.config")

  readonly property string statsPath: dataHome + "/sweaty/stats.json"
  readonly property string historyPath: dataHome + "/omarchy/sweaty/history.json"
  readonly property string configPath: configHome + "/omarchy/sweaty/config.json"

  // Settings (loaded from config.json)
  property int intervalMinutes: 30
  property int upperTarget: 100
  property int lowerTarget: 100
  property int coreTarget: 100
  property int cardioTarget: 100
  property bool autoPauseAtZero: true
  property bool notificationsEnabled: true
  property bool soundEnabled: true

  property string activePresetId: "full-body"
  property var presets: defaultPresets()
  property var exercises: defaultPresets()[0].exercises
  property var customAmounts: []

  // Live timer & exercise state
  property int currentIndex: 0
  property bool timerRunning: true
  property bool workoutDue: false
  property double nextDueTimestamp: 0
  property int secondsRemaining: 1800
  property string displayTime: "--:--"
  property bool notifiedForDue: false

  // Today's aggregated stats
  property int totalSetsToday: 0
  property int totalRepsToday: 0
  property int upperBodyReps: 0
  property int lowerBodyReps: 0
  property int coreReps: 0
  property int cardioReps: 0
  property var todayLogs: []

  // Multi-day history & streaks
  property var historyDays: ({})
  property int currentStreak: 0
  property int bestStreak: 0
  property int historyRevision: 0

  // Raw JSON objects preserved across saves
  property var storedStats: ({})
  property bool statsLoaded: false
  property bool savingStats: false
  property bool savingHistory: false
  property bool savingConfig: false

  readonly property var currentExercise: (exercises && exercises.length > 0)
    ? exercises[Math.max(0, Math.min(currentIndex, exercises.length - 1))]
    : ({ id: "pushups", name: "Push-ups", category: "Upper Body", targetMuscles: "Chest, Triceps & Shoulders", defaultAmount: 15, unit: "reps" })

  readonly property string nextExercise: currentExercise.name || "Push-ups"
  readonly property string nextCategory: currentExercise.category || "Upper Body"
  readonly property string targetMuscles: currentExercise.targetMuscles || "Chest, Triceps & Shoulders"
  readonly property int targetAmount: {
    if (customAmounts && currentIndex >= 0 && currentIndex < customAmounts.length) {
      var val = Number(customAmounts[currentIndex])
      if (val > 0) return val
    }
    return Number(currentExercise.defaultAmount) || 15
  }
  readonly property string unit: currentExercise.unit || "reps"

  function defaultPresets() {
    return [
      {
        id: "full-body",
        name: "Full Body Cycle",
        description: "Balanced upper, lower, core & cardio movement cycle",
        exercises: [
          { id: "pushups", name: "Push-ups", category: "Upper Body", targetMuscles: "Chest, Triceps & Shoulders", defaultAmount: 15, unit: "reps" },
          { id: "squats", name: "Bodyweight Squats", category: "Lower Body", targetMuscles: "Quads, Hamstrings & Glutes", defaultAmount: 20, unit: "reps" },
          { id: "plank", name: "Core Plank", category: "Core", targetMuscles: "Abdominals & Core Stability", defaultAmount: 45, unit: "sec" },
          { id: "dips", name: "Desk / Chair Dips", category: "Upper Body", targetMuscles: "Triceps & Chest", defaultAmount: 15, unit: "reps" },
          { id: "lunges", name: "Walking Lunges", category: "Lower Body", targetMuscles: "Quads, Glutes & Balance", defaultAmount: 20, unit: "reps" },
          { id: "climbers", name: "Mountain Climbers", category: "Cardio", targetMuscles: "Full Body & Dynamic Core", defaultAmount: 30, unit: "reps" },
          { id: "bridges", name: "Glute Bridges", category: "Lower Body", targetMuscles: "Glutes & Posterior Chain", defaultAmount: 20, unit: "reps" },
          { id: "crunches", name: "Bicycle Crunches", category: "Core", targetMuscles: "Obliques & Deep Core", defaultAmount: 25, unit: "reps" }
        ]
      },
      {
        id: "desk-reset",
        name: "Desk Reset",
        description: "Low-sweat posture, hip mobility & circulation breaks",
        exercises: [
          { id: "wall-pushups", name: "Incline Desk Push-ups", category: "Upper Body", targetMuscles: "Chest & Posture", defaultAmount: 15, unit: "reps" },
          { id: "calf-raises", name: "Standing Calf Raises", category: "Lower Body", targetMuscles: "Calves & Ankles", defaultAmount: 25, unit: "reps" },
          { id: "dead-bug", name: "Standing Knee Raises", category: "Core", targetMuscles: "Hip Flexors & Lower Core", defaultAmount: 20, unit: "reps" },
          { id: "jumping-jacks", name: "Jumping Jacks", category: "Cardio", targetMuscles: "Circulation & Shoulders", defaultAmount: 30, unit: "reps" }
        ]
      },
      {
        id: "upper-core",
        name: "Upper & Core Focus",
        description: "Push strength and trunk endurance between sprints",
        exercises: [
          { id: "pushups", name: "Push-ups", category: "Upper Body", targetMuscles: "Chest, Triceps & Shoulders", defaultAmount: 20, unit: "reps" },
          { id: "plank", name: "Core Plank", category: "Core", targetMuscles: "Abdominals & Core Stability", defaultAmount: 60, unit: "sec" },
          { id: "dips", name: "Desk / Chair Dips", category: "Upper Body", targetMuscles: "Triceps & Chest", defaultAmount: 15, unit: "reps" },
          { id: "crunches", name: "Bicycle Crunches", category: "Core", targetMuscles: "Obliques & Deep Core", defaultAmount: 30, unit: "reps" }
        ]
      }
    ]
  }

  function clamp(val, minVal, maxVal) {
    return Math.max(minVal, Math.min(maxVal, val))
  }

  function todayIsoDate() {
    var d = new Date()
    var y = d.getFullYear()
    var m = ("0" + (d.getMonth() + 1)).slice(-2)
    var day = ("0" + d.getDate()).slice(-2)
    return y + "-" + m + "-" + day
  }

  function nowIsoTimestamp() {
    return new Date().toISOString()
  }

  function formatMMSS(secs) {
    var s = Math.max(0, Math.floor(secs))
    var mins = Math.floor(s / 60)
    var rem = s % 60
    return ("0" + mins).slice(-2) + ":" + ("0" + rem).slice(-2)
  }

  function shellQuote(str) {
    return "'" + String(str || "").replace(/'/g, "'\\''") + "'"
  }

  function runShell(cmd) {
    if (root.bar && typeof root.bar.run === "function") {
      root.bar.run(cmd)
    } else {
      Quickshell.execDetached(["sh", "-c", cmd])
    }
  }

  function ensureStorageDirs() {
    var dirs = [
      dataHome + "/sweaty",
      dataHome + "/omarchy/sweaty",
      configHome + "/omarchy/sweaty"
    ]
    Quickshell.execDetached(["mkdir", "-p", dirs[0], dirs[1], dirs[2]])
  }

  function applyActivePresetExercises() {
    var found = null
    for (var i = 0; i < presets.length; i++) {
      if (presets[i].id === activePresetId) {
        found = presets[i]
        break
      }
    }
    if (!found && presets.length > 0) {
      found = presets[0]
      activePresetId = found.id
    }
    if (found && found.exercises && found.exercises.length > 0) {
      exercises = found.exercises
    }
    if (currentIndex < 0 || currentIndex >= exercises.length) {
      currentIndex = 0
    }
    syncCustomAmountsFromStored()
  }

  function syncCustomAmountsFromStored() {
    var byId = (storedStats && storedStats.customAmountsById) ? storedStats.customAmountsById : ({})
    var legacy = (storedStats && Array.isArray(storedStats.customAmounts)) ? storedStats.customAmounts : []
    var amounts = []
    for (var i = 0; i < exercises.length; i++) {
      var ex = exercises[i]
      var val = Number(byId[ex.id])
      if (!(val > 0) && i < legacy.length) {
        val = Number(legacy[i])
      }
      if (!(val > 0)) {
        val = Number(ex.defaultAmount) || 15
      }
      amounts.push(clamp(Math.round(val), 1, 5000))
    }
    customAmounts = amounts
  }

  function recalculateTodayStats() {
    var today = todayIsoDate()
    var days = (storedStats && storedStats.days) ? storedStats.days : ({})
    var todayObj = days[today] || ({})
    var logs = Array.isArray(todayObj.logs) ? todayObj.logs : []

    var sets = logs.length
    var reps = 0
    var upper = 0
    var lower = 0
    var core = 0
    var cardio = 0

    for (var i = 0; i < logs.length; i++) {
      var item = logs[i] || ({})
      var amt = Number(item.amount) || 0
      var cat = String(item.category || "")
      reps += amt
      if (cat === "Upper Body") upper += amt
      else if (cat === "Lower Body") lower += amt
      else if (cat === "Core") core += amt
      else if (cat === "Cardio") cardio += amt
    }

    totalSetsToday = sets
    totalRepsToday = reps
    upperBodyReps = upper
    lowerBodyReps = lower
    coreReps = core
    cardioReps = cardio
    todayLogs = logs
  }

  function updateClock() {
    if (!timerRunning) {
      displayTime = formatMMSS(secondsRemaining)
      workoutDue = false
      return
    }
    if (nextDueTimestamp <= 0) {
      displayTime = formatMMSS(intervalMinutes * 60)
      return
    }

    var now = Math.floor(Date.now() / 1000)
    var diff = Math.ceil(nextDueTimestamp - now)
    if (diff <= 0) {
      secondsRemaining = 0
      displayTime = "00:00"
      if (autoPauseAtZero) {
        var becameDue = !workoutDue
        workoutDue = true
        if (becameDue && !notifiedForDue) {
          notifiedForDue = true
          notifyWorkoutDue()
        }
      } else {
        // Auto-rollover if autoPauseAtZero is disabled
        nextDueTimestamp = now + intervalMinutes * 60
        secondsRemaining = intervalMinutes * 60
        workoutDue = false
        displayTime = formatMMSS(secondsRemaining)
        saveStats()
      }
    } else {
      secondsRemaining = diff
      workoutDue = false
      notifiedForDue = false
      displayTime = formatMMSS(diff)
    }
  }

  function notifyWorkoutDue() {
    if (soundEnabled) {
      playSound("complete")
    }
    if (notificationsEnabled) {
      var title = "Sweaty — Time to Move!"
      var body = nextExercise + " (" + targetAmount + " " + unit + ")"
      runShell("omarchy-notification-send " + shellQuote(title) + " " + shellQuote(body))
    }
  }

  function playSound(kind) {
    if (!soundEnabled) return
    var id = (kind === "due") ? "alarm-clock-elapsed" : "complete"
    runShell("(command -v canberra-gtk-play >/dev/null 2>&1 && canberra-gtk-play -i " + id + " >/dev/null 2>&1) || true")
  }

  function loadConfigText(text) {
    if (!text || !text.trim()) return
    try {
      var rootObj = JSON.parse(text)
      if (!rootObj || typeof rootObj !== "object") return

      var settings = rootObj.settings || ({})
      if (settings.intervalMinutes !== undefined) intervalMinutes = clamp(Number(settings.intervalMinutes) || 30, 1, 240)
      var targets = settings.dailyTargets || ({})
      if (targets.upper !== undefined) upperTarget = clamp(Number(targets.upper) || 100, 10, 5000)
      if (targets.lower !== undefined) lowerTarget = clamp(Number(targets.lower) || 100, 10, 5000)
      if (targets.core !== undefined) coreTarget = clamp(Number(targets.core) || 100, 10, 5000)
      if (targets.cardio !== undefined) cardioTarget = clamp(Number(targets.cardio) || 100, 10, 5000)
      if (settings.autoPauseAtZero !== undefined) autoPauseAtZero = Boolean(settings.autoPauseAtZero)
      if (settings.notificationsEnabled !== undefined) notificationsEnabled = Boolean(settings.notificationsEnabled)
      if (settings.soundEnabled !== undefined) soundEnabled = Boolean(settings.soundEnabled)

      if (Array.isArray(rootObj.presets) && rootObj.presets.length > 0) {
        var parsed = []
        for (var i = 0; i < rootObj.presets.length; i++) {
          var p = rootObj.presets[i]
          if (p && Array.isArray(p.exercises) && p.exercises.length > 0) {
            parsed.push(p)
          }
        }
        if (parsed.length > 0) {
          presets = parsed
        }
      }

      if (rootObj.activePresetId) {
        activePresetId = String(rootObj.activePresetId)
      }
      applyActivePresetExercises()
    } catch (e) {}
  }

  function loadStatsText(text) {
    var now = Math.floor(Date.now() / 1000)
    if (!text || !text.trim()) {
      statsLoaded = true
      if (nextDueTimestamp <= 0) {
        nextDueTimestamp = now + intervalMinutes * 60
        secondsRemaining = intervalMinutes * 60
        saveStats()
      }
      updateClock()
      return
    }

    try {
      var data = JSON.parse(text)
      if (!data || typeof data !== "object") return
      storedStats = data
      statsLoaded = true

      if (data.currentIndex !== undefined) {
        var idx = Number(data.currentIndex)
        currentIndex = (idx >= 0 && idx < exercises.length) ? idx : 0
      }

      syncCustomAmountsFromStored()

      timerRunning = (data.timerRunning !== undefined) ? Boolean(data.timerRunning) : true
      var savedSecs = (data.secondsRemaining !== undefined) ? Number(data.secondsRemaining) : (intervalMinutes * 60)

      if (data.nextDueTimestamp !== undefined && Number(data.nextDueTimestamp) > 0) {
        nextDueTimestamp = Number(data.nextDueTimestamp)
      } else {
        nextDueTimestamp = now + intervalMinutes * 60
      }

      if (!timerRunning) {
        secondsRemaining = savedSecs > 0 ? savedSecs : 0
        workoutDue = false
      } else {
        var diff = Math.ceil(nextDueTimestamp - now)
        if (diff <= 0) {
          secondsRemaining = 0
          workoutDue = autoPauseAtZero
        } else {
          secondsRemaining = diff
          workoutDue = false
        }
      }

      recalculateTodayStats()
      updateClock()
    } catch (e) {}
  }

  function loadHistoryText(text) {
    if (!text || !text.trim()) {
      historyDays = ({})
      recalculateStreaks()
      historyRevision++
      return
    }
    try {
      var data = JSON.parse(text)
      if (data && data.days && typeof data.days === "object") {
        historyDays = data.days
      }
    } catch (e) {}
    recalculateStreaks()
    historyRevision++
  }

  function isoDateOffset(daysOffset) {
    var d = new Date()
    d.setDate(d.getDate() + daysOffset)
    var y = d.getFullYear()
    var m = ("0" + (d.getMonth() + 1)).slice(-2)
    var day = ("0" + d.getDate()).slice(-2)
    return y + "-" + m + "-" + day
  }

  function recalculateStreaks() {
    var daysMap = historyDays || ({})
    var today = todayIsoDate()
    var cur = 0
    var offset = 0
    // If today has 0 sets yet, start streak check from yesterday
    if (!daysMap[today] || !(Number(daysMap[today].sets) > 0)) {
      offset = -1
    }
    while (offset > -400) {
      var key = isoDateOffset(offset)
      if (daysMap[key] && Number(daysMap[key].sets) > 0) {
        cur++
        offset--
      } else {
        break
      }
    }

    var best = 0
    var run = 0
    var sortedKeys = Object.keys(daysMap).sort()
    var prevDate = null
    for (var i = 0; i < sortedKeys.length; i++) {
      var k = sortedKeys[i]
      if (!daysMap[k] || !(Number(daysMap[k].sets) > 0)) {
        run = 0
        prevDate = null
        continue
      }
      var parts = k.split("-")
      var dt = new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]))
      if (prevDate !== null) {
        var diffDays = Math.round((dt.getTime() - prevDate.getTime()) / 86400000)
        run = (diffDays === 1) ? (run + 1) : 1
      } else {
        run = 1
      }
      if (run > best) best = run
      prevDate = dt
    }

    currentStreak = cur
    bestStreak = Math.max(best, cur)
  }

  function progressForDays(daysCount) {
    var count = clamp(Number(daysCount) || 7, 1, 365)
    var daysMap = historyDays || ({})
    var result = []
    for (var i = count - 1; i >= 0; i--) {
      var d = new Date()
      d.setDate(d.getDate() - i)
      var iso = d.getFullYear() + "-" + ("0" + (d.getMonth() + 1)).slice(-2) + "-" + ("0" + d.getDate()).slice(-2)
      var entry = daysMap[iso] || ({})
      var label = ("0" + (d.getMonth() + 1)).slice(-2) + "/" + ("0" + d.getDate()).slice(-2)
      result.push({
        date: iso,
        label: label,
        sets: Number(entry.sets) || 0,
        reps: Number(entry.reps) || 0,
        upper: Number(entry.upper) || 0,
        lower: Number(entry.lower) || 0,
        core: Number(entry.core) || 0,
        cardio: Number(entry.cardio) || 0
      })
    }
    return result
  }

  function saveStats() {
    var data = storedStats ? JSON.parse(JSON.stringify(storedStats)) : ({})
    var byId = (data.customAmountsById && typeof data.customAmountsById === "object") ? data.customAmountsById : ({})
    var amounts = []
    for (var i = 0; i < customAmounts.length; i++) {
      amounts.push(customAmounts[i])
      if (i < exercises.length) {
        byId[exercises[i].id] = customAmounts[i]
      }
    }
    data.customAmounts = amounts
    data.customAmountsById = byId
    data.timerRunning = timerRunning
    data.secondsRemaining = secondsRemaining
    data.currentIndex = currentIndex
    data.nextDueTimestamp = nextDueTimestamp

    storedStats = data
    savingStats = true
    statsFile.setText(JSON.stringify(data, null, 2) + "\n")
  }

  function saveHistory() {
    var today = todayIsoDate()
    var daysCopy = historyDays ? JSON.parse(JSON.stringify(historyDays)) : ({})
    daysCopy[today] = {
      sets: totalSetsToday,
      reps: totalRepsToday,
      upper: upperBodyReps,
      lower: lowerBodyReps,
      core: coreReps,
      cardio: cardioReps
    }

    // Prune entries older than 365 days
    var cutoff = new Date()
    cutoff.setDate(cutoff.getDate() - 364)
    var cutoffIso = cutoff.getFullYear() + "-" + ("0" + (cutoff.getMonth() + 1)).slice(-2) + "-" + ("0" + cutoff.getDate()).slice(-2)
    var keys = Object.keys(daysCopy)
    for (var i = 0; i < keys.length; i++) {
      if (keys[i] < cutoffIso) {
        delete daysCopy[keys[i]]
      }
    }

    historyDays = daysCopy
    recalculateStreaks()
    historyRevision++
    savingHistory = true
    historyFile.setText(JSON.stringify({ days: daysCopy }, null, 2) + "\n")
  }

  function saveConfig() {
    var payload = {
      activePresetId: activePresetId,
      presets: presets,
      settings: {
        intervalMinutes: intervalMinutes,
        dailyTargets: {
          upper: upperTarget,
          lower: lowerTarget,
          core: coreTarget,
          cardio: cardioTarget
        },
        autoPauseAtZero: autoPauseAtZero,
        notificationsEnabled: notificationsEnabled,
        soundEnabled: soundEnabled
      }
    }
    savingConfig = true
    configFile.setText(JSON.stringify(payload, null, 2) + "\n")
  }

  function selectPreset(presetId) {
    for (var i = 0; i < presets.length; i++) {
      if (presets[i].id === presetId) {
        activePresetId = presetId
        currentIndex = 0
        applyActivePresetExercises()
        saveConfig()
        saveStats()
        return true
      }
    }
    return false
  }

  function updateSettings(intervalMins, upperT, lowerT, coreT, cardioT, autoPause, notif, sound) {
    var oldInterval = intervalMinutes
    intervalMinutes = clamp(Math.round(Number(intervalMins) || 30), 1, 240)
    upperTarget = clamp(Math.round(Number(upperT) || 100), 10, 5000)
    lowerTarget = clamp(Math.round(Number(lowerT) || 100), 10, 5000)
    coreTarget = clamp(Math.round(Number(coreT) || 100), 10, 5000)
    cardioTarget = clamp(Math.round(Number(cardioT) || 100), 10, 5000)
    autoPauseAtZero = Boolean(autoPause)
    notificationsEnabled = Boolean(notif)
    soundEnabled = Boolean(sound)

    saveConfig()
    if (oldInterval !== intervalMinutes && timerRunning && !workoutDue) {
      var now = Math.floor(Date.now() / 1000)
      var maxSecs = intervalMinutes * 60
      if (secondsRemaining > maxSecs) {
        nextDueTimestamp = now + maxSecs
        secondsRemaining = maxSecs
      }
      saveStats()
      updateClock()
    }
    return true
  }

  function adjustTargetAmount(delta) {
    if (!exercises || exercises.length === 0) return false
    var next = customAmounts ? customAmounts.slice() : []
    while (next.length < exercises.length) {
      next.push(Number(exercises[next.length].defaultAmount) || 15)
    }
    var idx = clamp(currentIndex, 0, exercises.length - 1)
    next[idx] = clamp((Number(next[idx]) || 15) + Number(delta), 1, 5000)
    customAmounts = next
    saveStats()
    return true
  }

  function resetAllStats() {
    var data = storedStats ? JSON.parse(JSON.stringify(storedStats)) : ({})
    data.days = ({})
    storedStats = data
    historyDays = ({})
    recalculateTodayStats()
    recalculateStreaks()
    historyRevision++
    saveStats()
    savingHistory = true
    historyFile.setText(JSON.stringify({ days: ({}) }, null, 2) + "\n")
    return true
  }

  function completeCurrentWorkout() {
    if (!exercises || exercises.length === 0) return false

    var today = todayIsoDate()
    var data = storedStats ? JSON.parse(JSON.stringify(storedStats)) : ({})
    if (!data.days || typeof data.days !== "object") data.days = ({})
    if (!data.days[today] || typeof data.days[today] !== "object") data.days[today] = ({})
    if (!Array.isArray(data.days[today].logs)) data.days[today].logs = []

    var amt = targetAmount
    var entry = {
      exerciseId: currentExercise.id,
      name: nextExercise,
      category: nextCategory,
      amount: amt,
      unit: unit,
      timestamp: nowIsoTimestamp()
    }
    data.days[today].logs.push(entry)
    storedStats = data

    currentIndex = (currentIndex + 1) % exercises.length
    var now = Math.floor(Date.now() / 1000)
    var secs = intervalMinutes * 60
    nextDueTimestamp = now + secs
    secondsRemaining = secs
    workoutDue = false
    timerRunning = true
    notifiedForDue = false

    recalculateTodayStats()
    saveStats()
    saveHistory()
    updateClock()

    playSound("complete")
    if (notificationsEnabled) {
      runShell("omarchy-notification-send " + shellQuote("Sweaty") + " " + shellQuote("Completed " + amt + " " + unit + " of " + entry.name))
    }
    return true
  }

  function skipExercise() {
    if (!exercises || exercises.length === 0) return false
    currentIndex = (currentIndex + 1) % exercises.length
    saveStats()
    return true
  }

  function previousExercise() {
    if (!exercises || exercises.length === 0) return false
    currentIndex = (currentIndex - 1 + exercises.length) % exercises.length
    saveStats()
    return true
  }

  function toggleTimer() {
    var now = Math.floor(Date.now() / 1000)
    if (timerRunning) {
      updateClock()
      timerRunning = false
    } else {
      timerRunning = true
      nextDueTimestamp = now + Math.max(1, secondsRemaining)
      workoutDue = false
      notifiedForDue = false
    }
    saveStats()
    updateClock()
  }

  function resetTimer() {
    var now = Math.floor(Date.now() / 1000)
    var secs = intervalMinutes * 60
    nextDueTimestamp = now + secs
    secondsRemaining = secs
    workoutDue = false
    timerRunning = true
    notifiedForDue = false
    saveStats()
    updateClock()
  }

  Component.onCompleted: {
    ensureStorageDirs()
    if (nextDueTimestamp <= 0) {
      var now = Math.floor(Date.now() / 1000)
      nextDueTimestamp = now + intervalMinutes * 60
      secondsRemaining = intervalMinutes * 60
      updateClock()
    }
  }

  Timer {
    id: tickTimer
    interval: 1000
    running: root.timerRunning && !root.workoutDue
    repeat: true
    triggeredOnStart: true
    onTriggered: root.updateClock()
  }

  FileView {
    id: configFile
    path: root.configPath
    watchChanges: true
    printErrors: false
    onLoaded: root.loadConfigText(text())
    onFileChanged: {
      if (root.savingConfig) {
        root.savingConfig = false
        return
      }
      reload()
    }
  }

  FileView {
    id: statsFile
    path: root.statsPath
    watchChanges: true
    printErrors: false
    onLoaded: root.loadStatsText(text())
    onLoadFailed: root.loadStatsText("")
    onFileChanged: {
      if (root.savingStats) {
        root.savingStats = false
        return
      }
      reload()
    }
  }

  FileView {
    id: historyFile
    path: root.historyPath
    watchChanges: true
    printErrors: false
    onLoaded: root.loadHistoryText(text())
    onLoadFailed: root.loadHistoryText("")
    onFileChanged: {
      if (root.savingHistory) {
        root.savingHistory = false
        return
      }
      reload()
    }
  }
}
