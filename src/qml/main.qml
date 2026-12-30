import Cutie
import Cutie.Store
import QtQuick
import QtQuick.Layouts

CutieWindow {
    id: mainWindow
    width: 400
    height: 800
    visible: true
    title: qsTr("Calendar")

    // ── Calendar State ───────────────────────────────────────────────────────
    readonly property date today: new Date()
    property int viewYear: today.getFullYear()
    property int viewMonth: today.getMonth() // 0 = January .. 11 = December
    property date selectedDate: new Date(today.getFullYear(), today.getMonth(), today.getDate())

    readonly property var monthNames: [
        qsTr("January"), qsTr("February"), qsTr("March"), qsTr("April"),
        qsTr("May"), qsTr("June"), qsTr("July"), qsTr("August"),
        qsTr("September"), qsTr("October"), qsTr("November"), qsTr("December")
    ]
    readonly property var weekdayNames: [
        qsTr("Sun"), qsTr("Mon"), qsTr("Tue"), qsTr("Wed"),
        qsTr("Thu"), qsTr("Fri"), qsTr("Sat")
    ]

    // ── Persistent Notes via CutieStore (keyed by "YYYY-MM-DD") ─────────────
    CutieStore {
        id: notesStore
        appName: "cutie-calendar"
        storeName: "calendarNotes"
    }

    // Helper: format a JS Date as "YYYY-MM-DD" for CutieStore keys
    function dateKey(year, month, day) {
        var m = month + 1
        return year + "-" + (m < 10 ? "0" : "") + m + "-" + (day < 10 ? "0" : "") + day
    }

    readonly property string selectedKey: dateKey(
        selectedDate.getFullYear(),
        selectedDate.getMonth(),
        selectedDate.getDate()
    )

    // List of note strings for the currently selected date
    readonly property var selectedNotes: {
        var all = notesStore.data
        if (all && selectedKey in all && Array.isArray(all[selectedKey])) {
            return all[selectedKey]
        }
        return []
    }

    function hasNotesFor(storeData, year, month, day) {
        var key = dateKey(year, month, day)
        return storeData && (key in storeData) && Array.isArray(storeData[key]) && storeData[key].length > 0
    }

    function addNote(text) {
        var trimmed = text.trim()
        if (trimmed.length === 0)
            return

        // Clone the store object so CutieStore detects the change and saves it
        var all = notesStore.data ? Object.assign({}, notesStore.data) : {}
        var list = (selectedKey in all && Array.isArray(all[selectedKey]))
            ? all[selectedKey].slice()
            : []
        list.push(trimmed)
        all[selectedKey] = list
        notesStore.data = all
    }

    function removeNote(index) {
        var all = notesStore.data ? Object.assign({}, notesStore.data) : {}
        if (!(selectedKey in all) || !Array.isArray(all[selectedKey]))
            return

        var list = all[selectedKey].slice()
        list.splice(index, 1)
        if (list.length === 0) {
            delete all[selectedKey]
        } else {
            all[selectedKey] = list
        }
        notesStore.data = all
    }

    function previousMonth() {
        if (viewMonth === 0) {
            viewMonth = 11
            viewYear -= 1
        } else {
            viewMonth -= 1
        }
    }

    function nextMonth() {
        if (viewMonth === 11) {
            viewMonth = 0
            viewYear += 1
        } else {
            viewMonth += 1
        }
    }

    function goToToday() {
        viewYear = today.getFullYear()
        viewMonth = today.getMonth()
        selectedDate = new Date(today.getFullYear(), today.getMonth(), today.getDate())
    }

    // Build the 42-cell grid (leading blanks + days of the current month)
    readonly property var monthCells: {
        var firstWeekday = new Date(viewYear, viewMonth, 1).getDay()
        var daysInMonth = new Date(viewYear, viewMonth + 1, 0).getDate()
        var cells = []
        for (var i = 0; i < firstWeekday; ++i) {
            cells.push({ day: 0 })
        }
        for (var d = 1; d <= daysInMonth; ++d) {
            cells.push({ day: d })
        }
        return cells
    }

    initialPage: CutiePage {
        width: mainWindow.width
        height: mainWindow.height

        Flickable {
            anchors.fill: parent
            contentHeight: mainColumn.height + 40
            clip: true

            Column {
                id: mainColumn
                width: parent.width
                spacing: 20

                CutiePageHeader {
                    width: parent.width
                    title: mainWindow.title
                }

                // ── Month Calendar Card ──────────────────────────────────────
                Card {
                    spacing: 14

                    // Month navigation header: <  December 2026  Today  >
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        CutieButton {
                            text: "<"
                            implicitWidth: 40
                            onClicked: mainWindow.previousMonth()
                        }

                        CutieLabel {
                            text: mainWindow.monthNames[mainWindow.viewMonth] + " " + mainWindow.viewYear
                            font.pixelSize: 18
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            Layout.fillWidth: true
                        }

                        CutieButton {
                            text: qsTr("Today")
                            onClicked: mainWindow.goToToday()
                        }

                        CutieButton {
                            text: ">"
                            implicitWidth: 40
                            onClicked: mainWindow.nextMonth()
                        }
                    }

                    // Weekday headers (Sun .. Sat)
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 7
                        columnSpacing: 4

                        Repeater {
                            model: mainWindow.weekdayNames

                            CutieLabel {
                                text: modelData
                                font.pixelSize: 12
                                font.bold: true
                                opacity: 0.65
                                horizontalAlignment: Text.AlignHCenter
                                Layout.fillWidth: true
                            }
                        }
                    }

                    // Day cells grid
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 7
                        columnSpacing: 4
                        rowSpacing: 6

                        Repeater {
                            model: mainWindow.monthCells

                            Rectangle {
                                id: dayCell
                                Layout.fillWidth: true
                                Layout.preferredHeight: 42
                                radius: 10

                                readonly property int dayNum: modelData.day
                                readonly property bool isValid: dayNum > 0
                                readonly property bool isToday: isValid
                                    && mainWindow.viewYear === mainWindow.today.getFullYear()
                                    && mainWindow.viewMonth === mainWindow.today.getMonth()
                                    && dayNum === mainWindow.today.getDate()
                                readonly property bool isSelected: isValid
                                    && mainWindow.viewYear === mainWindow.selectedDate.getFullYear()
                                    && mainWindow.viewMonth === mainWindow.selectedDate.getMonth()
                                    && dayNum === mainWindow.selectedDate.getDate()
                                readonly property bool hasNotes: isValid
                                    && mainWindow.hasNotesFor(notesStore.data, mainWindow.viewYear, mainWindow.viewMonth, dayNum)

                                color: isSelected ? Atmosphere.primaryColor : "transparent"
                                border.color: isToday && !isSelected ? Atmosphere.primaryColor : "transparent"
                                border.width: isToday && !isSelected ? 2 : 0

                                Column {
                                    anchors.centerIn: parent
                                    spacing: 3
                                    visible: dayCell.isValid

                                    CutieLabel {
                                        text: dayCell.isValid ? dayCell.dayNum : ""
                                        font.pixelSize: 14
                                        font.bold: dayCell.isSelected || dayCell.isToday
                                        anchors.horizontalCenter: parent.horizontalCenter
                                    }

                                    // Small dot indicator when the date has at least one note
                                    Rectangle {
                                        width: 5
                                        height: 5
                                        radius: 2.5
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        color: Atmosphere.textColor
                                        opacity: dayCell.hasNotes ? 0.9 : 0.0
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    enabled: dayCell.isValid
                                    onClicked: {
                                        mainWindow.selectedDate = new Date(
                                            mainWindow.viewYear,
                                            mainWindow.viewMonth,
                                            dayCell.dayNum
                                        )
                                    }
                                }
                            }
                        }
                    }
                }

                // ── Notes for Selected Date Card ─────────────────────────────
                Card {
                    spacing: 12

                    CutieLabel {
                        text: Qt.formatDate(mainWindow.selectedDate, "dddd, MMM d, yyyy")
                        font.pixelSize: 16
                        font.bold: true
                    }

                    // Input row to add a note for the selected date
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        CutieTextField {
                            id: noteInput
                            Layout.fillWidth: true
                            placeholderText: qsTr("Add a note for this date...")
                            onAccepted: {
                                mainWindow.addNote(noteInput.text)
                                noteInput.text = ""
                            }
                        }

                        CutieButton {
                            text: qsTr("Add")
                            onClicked: {
                                mainWindow.addNote(noteInput.text)
                                noteInput.text = ""
                            }
                        }
                    }

                    CutieLabel {
                        visible: mainWindow.selectedNotes.length === 0
                        text: qsTr("No notes for this date.")
                        font.pixelSize: 13
                        opacity: 0.65
                    }

                    Repeater {
                        model: mainWindow.selectedNotes

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                CutieLabel {
                                    text: "• " + modelData
                                    font.pixelSize: 14
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                CutieButton {
                                    text: "×"
                                    implicitWidth: 36
                                    color: "transparent"
                                    onClicked: mainWindow.removeNote(index)
                                }
                            }

                            Rectangle {
                                visible: index < mainWindow.selectedNotes.length - 1
                                Layout.fillWidth: true
                                height: 1
                                color: Atmosphere.secondaryAlphaColor
                                opacity: 0.15
                            }
                        }
                    }
                }
            }
        }
    }
}
