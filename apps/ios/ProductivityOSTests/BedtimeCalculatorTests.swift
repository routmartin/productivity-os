import Foundation
import XCTest
@testable import ProductivityOS

final class BedtimeCalculatorTests: XCTestCase {
    private func habit(_ id: String, minutes: Int? = nil, completed: Bool = false) -> ScheduleNode {
        ScheduleNode(id: id, type: .habit, phase: .morning, title: id, durationMinutes: minutes, completed: completed)
    }

    private func task(_ id: String, done: Int, total: Int) -> ScheduleNode {
        ScheduleNode(id: id, type: .task, phase: .deepFocus, title: id, completedMinutes: done, totalMinutes: total)
    }

    func testAllCompletedYieldsNoOverflowEvenAfterBedtime() {
        let nodes = [habit("h1", completed: true), task("t1", done: 60, total: 60)]

        let result = BedtimeCalculator.calculate(targetBedtime: "22:30", nodes: nodes, nowMinutes: 23 * 60)

        XCTAssertEqual(result.overflowMinutes, 0)
        XCTAssertEqual(result.projectedBedtime, "22:30")
        XCTAssertFalse(result.isOverflowing)
        XCTAssertEqual(result.statusMessage, "On track for 22:30 bedtime")
    }

    func testUnfinishedItemsThatStillFitYieldNoOverflow() {
        let nodes = [habit("h1"), habit("h2"), task("t1", done: 0, total: 60), task("t2", done: 0, total: 90)]

        let result = BedtimeCalculator.calculate(targetBedtime: "23:20", nodes: nodes, nowMinutes: 9 * 60)

        XCTAssertEqual(result.overflowMinutes, 0)
        XCTAssertEqual(result.projectedBedtime, "23:20")
    }

    func testOverflowIsTheWorkThatDoesNotFit() {
        // 20m habit + 40m left of a 60m task, starting 22:45, ends 23:45.
        let nodes = [habit("h1", minutes: 20), task("t1", done: 20, total: 60)]

        let result = BedtimeCalculator.calculate(targetBedtime: "23:20", nodes: nodes, nowMinutes: 22 * 60 + 45)

        XCTAssertEqual(result.overflowMinutes, 25)
        XCTAssertEqual(result.projectedBedtime, "23:45")
        XCTAssertEqual(result.statusMessage, "Schedule overflow: Bedtime shifts by 25m")
    }

    func testProjectionCrossesMidnight() {
        let nodes = [task("t1", done: 0, total: 90)]

        let result = BedtimeCalculator.calculate(targetBedtime: "23:20", nodes: nodes, nowMinutes: 23 * 60)

        XCTAssertEqual(result.overflowMinutes, 70)
        XCTAssertEqual(result.projectedBedtime, "00:30")
    }

    func testItemsWhoseSlotHasEndedCountAsSkipped() {
        let nodes = [
            ScheduleNode(id: "missed", type: .habit, phase: .morning, title: "Missed", time: "07:00", durationMinutes: 600, completed: false),
            ScheduleNode(id: "running", type: .habit, phase: .bedtime, title: "Running", time: "22:45", durationMinutes: 60, completed: false)
        ]

        let result = BedtimeCalculator.calculate(targetBedtime: "23:20", nodes: nodes, nowMinutes: 23 * 60)

        // Only the running item counts: 23:00 + 60m.
        XCTAssertEqual(result.projectedBedtime, "00:00")
        XCTAssertEqual(result.overflowMinutes, 40)
    }

    func testAnotherDayNeverOverflows() {
        let nodes = [task("t1", done: 0, total: 2000)]

        let result = BedtimeCalculator.calculate(targetBedtime: "23:20", nodes: nodes, nowMinutes: nil)

        XCTAssertFalse(result.isOverflowing)
    }
}
