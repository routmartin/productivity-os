import XCTest
@testable import ProductivityOS

/// ios-schedule-planner-buddy.md — AC-003 (buddy mood reflects today's progress).
final class SchedulePlannerBuddyTests: XCTestCase {

    private func node(_ id: String, _ type: ScheduleNodeType, _ phase: SchedulePhaseId, done: Bool?) -> ScheduleNode {
        ScheduleNode(id: id, type: type, phase: phase, title: id, completed: done)
    }

    func testRoutineWithNoStepsIsSleepy() {
        XCTAssertEqual(PlannerBuddyMood.mood(for: [], tab: .routine), .sleepy)
    }

    func testAnchorsAloneDoNotCountAsSteps() {
        let nodes = [
            node("wake", .anchor, .morning, done: true),
            node("bedtime", .anchor, .bedtime, done: false)
        ]
        XCTAssertEqual(PlannerBuddyMood.mood(for: nodes, tab: .routine), .sleepy)
    }

    func testRoutinePartiallyDoneIsHappy() {
        let nodes = [
            node("hydrate", .habit, .morning, done: true),
            node("cardio", .habit, .morning, done: false),
            node("bedtime", .anchor, .bedtime, done: false)
        ]
        XCTAssertEqual(PlannerBuddyMood.mood(for: nodes, tab: .routine), .happy)
    }

    func testRoutineAllDoneIsProudAndIgnoresUnfinishedAnchors() {
        let nodes = [
            node("hydrate", .habit, .morning, done: true),
            node("walk", .recharge, .afternoon, done: true),
            node("bedtime", .anchor, .bedtime, done: false)
        ]
        XCTAssertEqual(PlannerBuddyMood.mood(for: nodes, tab: .routine), .proud)
    }

    func testMissingCompletionCountsAsNotDone() {
        let nodes = [node("hydrate", .habit, .morning, done: nil)]
        XCTAssertEqual(PlannerBuddyMood.mood(for: nodes, tab: .routine), .happy)
    }

    func testRoutineIgnoresDeepFocusSteps() {
        let nodes = [
            node("hydrate", .habit, .morning, done: true),
            node("top1", .task, .deepFocus, done: false)
        ]
        XCTAssertEqual(PlannerBuddyMood.mood(for: nodes, tab: .routine), .proud)
    }

    func testDeepWorkUsesOnlyDeepFocusSteps() {
        let routineOnly = [node("hydrate", .habit, .morning, done: false)]
        XCTAssertEqual(PlannerBuddyMood.mood(for: routineOnly, tab: .deepWork), .sleepy)

        let deep = [
            node("top1", .task, .deepFocus, done: true),
            node("top2", .task, .deepFocus, done: false)
        ]
        XCTAssertEqual(PlannerBuddyMood.mood(for: deep, tab: .deepWork), .happy)

        let deepDone = [node("top1", .task, .deepFocus, done: true)]
        XCTAssertEqual(PlannerBuddyMood.mood(for: deepDone, tab: .deepWork), .proud)
    }
}
