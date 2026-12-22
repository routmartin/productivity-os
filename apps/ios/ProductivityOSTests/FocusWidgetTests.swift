import XCTest
#if canImport(FocusWidgetShared)
import FocusWidgetShared
#endif
@testable import ProductivityOS

final class FocusWidgetTests: XCTestCase {
    private var suiteName: String!

    override func setUp() {
        super.setUp()
        suiteName = "FocusWidgetTests.\(UUID().uuidString)"
        FocusWidgetSnapshot.defaults = UserDefaults(suiteName: suiteName)
        FocusWidgetSnapshot.clear()
    }

    override func tearDown() {
        FocusWidgetSnapshot.clear()
        UserDefaults(suiteName: suiteName)?.removePersistentDomain(forName: suiteName)
        FocusWidgetSnapshot.defaults = nil
        super.tearDown()
    }

    // MARK: - Helpers

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current
        return calendar
    }

    private func date(hour: Int, minute: Int, day: Int = 21) -> Date {
        calendar.date(from: DateComponents(
            year: 2026,
            month: 12,
            day: day,
            hour: hour,
            minute: minute
        ))!
    }

    private func item(
        _ id: String,
        _ title: String,
        at time: String,
        duration: Int? = 30,
        kind: FocusWidgetScheduleKind = .habit,
        completed: Bool = false
    ) -> FocusWidgetScheduleItem {
        FocusWidgetScheduleItem(
            id: id,
            title: title,
            startTime: time,
            durationMinutes: duration,
            kind: kind,
            isCompleted: completed
        )
    }

    // MARK: - 1. JSON Encoding & Decoding

    func testSnapshotJSONEncodingAndDecoding() throws {
        let first = FocusWidgetScheduleItem(
            id: "habit-1",
            title: "Hydration",
            subtitle: "Morning stack",
            startTime: "06:45",
            durationMinutes: 15,
            kind: .habit,
            isCompleted: true,
            phase: "morning"
        )
        let second = FocusWidgetScheduleItem(
            id: "task-1",
            title: "Deep work block",
            subtitle: "Protected focus",
            startTime: "09:00",
            durationMinutes: 90,
            kind: .task,
            isCompleted: false,
            phase: "deep-focus"
        )
        let timestamp = Date(timeIntervalSince1970: 1_700_000_000)
        let original = FocusWidgetSnapshot(
            date: "2026-12-21",
            items: [first, second],
            updatedAt: timestamp,
            windowSlotMinutes: 120
        )

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(FocusWidgetSnapshot.self, from: data)

        XCTAssertEqual(decoded, original)
        XCTAssertEqual(decoded.items.count, 2)
        XCTAssertEqual(decoded.items[0].id, "habit-1")
        XCTAssertEqual(decoded.items[0].title, "Hydration")
        XCTAssertEqual(decoded.items[0].startTime, "06:45")
        XCTAssertEqual(decoded.items[0].durationMinutes, 15)
        XCTAssertEqual(decoded.items[0].kind, .habit)
        XCTAssertTrue(decoded.items[0].isCompleted)
        XCTAssertEqual(decoded.items[1].kind, .task)
        XCTAssertEqual(decoded.windowSlotMinutes, 120)
        XCTAssertEqual(decoded.date, "2026-12-21")
    }

    // MARK: - 2. Schedule Mapping

    func testScheduleMappingSkipsUntimedNodesAndSortsByStartTime() {
        let graph = ScheduleGraph(
            date: "2026-12-21",
            nodes: [
                ScheduleNode(
                    id: "untimed",
                    type: .habit,
                    phase: .morning,
                    title: "No time",
                    order: 0
                ),
                ScheduleNode(
                    id: "task-1",
                    type: .task,
                    phase: .deepFocus,
                    title: "Deep work",
                    time: "09:00",
                    durationMinutes: 90,
                    projectName: "Core",
                    order: 3
                ),
                ScheduleNode(
                    id: "anchor-wake",
                    type: .anchor,
                    phase: .morning,
                    title: "Wake up",
                    durationMinutes: 15,
                    anchorKind: "wake",
                    targetTime: "06:30",
                    order: 1
                ),
                ScheduleNode(
                    id: "habit-1",
                    type: .habit,
                    phase: .morning,
                    title: "Hydration",
                    subtitle: "Drink water",
                    time: "07:00",
                    durationMinutes: 15,
                    completed: true,
                    order: 2
                ),
            ],
            edges: []
        )

        let mapped = FocusWidgetPublisher.mapSchedule(graph)

        XCTAssertEqual(mapped.map(\.id), ["anchor-wake", "habit-1", "task-1"])
        XCTAssertEqual(mapped[0].startTime, "06:30")
        XCTAssertEqual(mapped[0].kind, .anchor)
        XCTAssertEqual(mapped[1].subtitle, "Drink water")
        XCTAssertTrue(mapped[1].isCompleted)
        XCTAssertEqual(mapped[2].subtitle, "Core")
        XCTAssertEqual(mapped[2].kind, .task)
        XCTAssertEqual(mapped[2].durationMinutes, 90)
    }

    // MARK: - 3. Near-Time Selection (3:49 → 2–5 PM)

    func testNearTimeSelectionAt349UsesTwoToFiveWindow() {
        let snapshot = FocusWidgetSnapshot(
            date: "2026-12-21",
            items: [
                item("early", "Early lunch", at: "11:00", duration: 60),
                item("done", "Deep work", at: "15:10", duration: 15, completed: true),
                item("now", "Hydration walk", at: "15:30", duration: 30),
                item("next", "Plan next block", at: "15:50", duration: 10),
                item("later", "Evening routine", at: "19:00", duration: 30),
            ]
        )
        let now = date(hour: 15, minute: 49)

        let selection = snapshot.selection(at: now, calendar: calendar)

        XCTAssertEqual(selection.windowStartMinute, 14 * 60)
        XCTAssertEqual(selection.windowEndMinute, 17 * 60)
        XCTAssertEqual(selection.rangeLabel, "2–5 PM")
        XCTAssertEqual(selection.headerLabel, "2–5 PM")
        XCTAssertFalse(selection.isFallback)
        XCTAssertEqual(selection.items.map(\.id), ["done", "now", "next"])

        let walk = snapshot.items.first { $0.id == "now" }!
        let next = snapshot.items.first { $0.id == "next" }!
        XCTAssertEqual(walk.status(at: now, calendar: calendar), .current)
        XCTAssertEqual(next.status(at: now, calendar: calendar), .upcoming)
    }

    func testWindowAlignsByClockSlotAndIsFlexible() {
        let snapshot = FocusWidgetSnapshot(
            date: "2026-12-21",
            items: [
                item("focus", "Afternoon block", at: "15:30", duration: 60)
            ],
            windowSlotMinutes: 90
        )
        let now = date(hour: 15, minute: 49)

        let selection = snapshot.selection(at: now, calendar: calendar)

        XCTAssertEqual(selection.windowStartMinute, 14 * 60 + 30)
        XCTAssertEqual(selection.windowEndMinute, 16 * 60)
        XCTAssertEqual(selection.rangeLabel, "2:30–4 PM")
        XCTAssertEqual(selection.items.map(\.id), ["focus"])

        // Explicit override remains supported (2-hour window).
        let earlyMorning = date(hour: 3, minute: 49)
        let morningSelection = FocusWidgetSnapshot(
            date: "2026-12-21",
            items: [item("walk", "Morning walk", at: "03:30", duration: 30)],
            windowSlotMinutes: 120
        ).selection(at: earlyMorning, calendar: calendar)
        XCTAssertEqual(morningSelection.rangeLabel, "2–4 AM")
        XCTAssertEqual(morningSelection.headerLabel, "2–4 AM")
    }

    func testSelectionFallsBackToNextUpcomingWhenWindowIsEmpty() {
        let snapshot = FocusWidgetSnapshot(
            date: "2026-12-21",
            items: [
                item("later", "Evening routine", at: "19:00", duration: 30)
            ]
        )
        let now = date(hour: 15, minute: 49)

        let selection = snapshot.selection(at: now, calendar: calendar)

        XCTAssertTrue(selection.isFallback)
        XCTAssertEqual(selection.headerLabel, "UP NEXT")
        XCTAssertEqual(selection.rangeLabel, "2–5 PM")
        XCTAssertEqual(selection.items.map(\.id), ["later"])
    }

    func testSelectionKeepsCompletedWindowItemsWhenNothingAhead() {
        let snapshot = FocusWidgetSnapshot(
            date: "2026-12-21",
            items: [
                item("done-1", "Deep work", at: "15:10", duration: 30, completed: true),
                item("done-2", "Walk", at: "16:30", duration: 30, completed: true),
            ]
        )
        let now = date(hour: 16, minute: 45)

        let selection = snapshot.selection(at: now, calendar: calendar)

        XCTAssertFalse(selection.isFallback)
        XCTAssertEqual(selection.items.map(\.id), ["done-1", "done-2"])
        XCTAssertEqual(selection.headerLabel, "3–6 PM")
    }

    // MARK: - 4. Timeline Transitions

    func testTimelineDatesIncludeWindowAndRoutineTransitions() {
        let snapshot = FocusWidgetSnapshot(
            date: "2026-12-21",
            items: [
                item("walk", "Hydration walk", at: "15:30", duration: 30)
            ]
        )
        let now = date(hour: 15, minute: 49)

        let dates = snapshot.timelineDates(from: now, calendar: calendar)

        XCTAssertFalse(dates.isEmpty)
        XCTAssertTrue(dates.allSatisfy { $0 > now })
        // Routine end (and hour boundary) at 16:00, plus the next hour shift.
        XCTAssertTrue(dates.contains { FocusWidgetDate.minuteOfDay($0, calendar: calendar) == 16 * 60 })
        XCTAssertTrue(dates.contains { FocusWidgetDate.minuteOfDay($0, calendar: calendar) == 17 * 60 })
        XCTAssertEqual(dates, dates.sorted())
    }

    // MARK: - 5. Snapshot Persistence, Day Matching & Logout Clearing

    func testSnapshotSaveLoadDayMatchAndClear() {
        let now = date(hour: 15, minute: 49)
        let snapshot = FocusWidgetSnapshot(
            date: "2026-12-21",
            items: [item("walk", "Hydration walk", at: "15:30", duration: 30)],
            updatedAt: now
        )

        snapshot.save()
        let loaded = FocusWidgetSnapshot.load()
        XCTAssertEqual(loaded, snapshot)
        XCTAssertTrue(loaded?.isForDay(containing: now, calendar: calendar) ?? false)
        XCTAssertFalse(loaded?.isForDay(containing: date(hour: 8, minute: 0, day: 22), calendar: calendar) ?? true)

        // Simulate a legacy task snapshot still sitting in the container.
        FocusWidgetSnapshot.defaults?.set(Data("legacy".utf8), forKey: FocusWidgetShared.legacyTasksSnapshotKey)

        FocusWidgetPublisher.clear()

        XCTAssertNil(FocusWidgetSnapshot.load())
        XCTAssertNil(FocusWidgetSnapshot.defaults?.data(forKey: FocusWidgetShared.legacyTasksSnapshotKey))
    }

    func testPublishStoresScheduleSnapshotForToday() {
        let graph = ScheduleGraph(
            date: "2026-12-21",
            nodes: [
                ScheduleNode(
                    id: "habit-hydration",
                    type: .habit,
                    phase: .morning,
                    title: "Hydration",
                    time: "06:45",
                    durationMinutes: 15,
                    completed: true,
                    order: 1
                ),
                ScheduleNode(
                    id: "task-deep",
                    type: .task,
                    phase: .deepFocus,
                    title: "Deep work",
                    time: "09:00",
                    durationMinutes: 90,
                    order: 2
                ),
            ],
            edges: []
        )
        let now = date(hour: 15, minute: 49)

        FocusWidgetPublisher.publish(graph, now: now, calendar: calendar)

        let loaded = FocusWidgetSnapshot.load()
        XCTAssertEqual(loaded?.date, "2026-12-21")
        XCTAssertEqual(loaded?.items.map(\.id), ["habit-hydration", "task-deep"])
        XCTAssertEqual(loaded?.windowSlotMinutes, FocusWidgetSnapshot.defaultWindowSlotMinutes)
        XCTAssertEqual(loaded?.updatedAt, now)
    }
}
