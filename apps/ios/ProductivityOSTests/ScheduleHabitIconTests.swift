import XCTest
@testable import ProductivityOS

final class ScheduleHabitIconTests: XCTestCase {

    private let allValid: (String) -> Bool = { _ in true }
    private let onlyDrop: (String) -> Bool = { $0 == "drop.fill" }

    func testWebLucideNamesResolveToSingleSFSymbol() {
        XCTAssertEqual(ScheduleHabitIcon.resolve("Target", available: allValid), "target")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Droplets", available: allValid), "drop.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Dumbbell", available: allValid), "dumbbell.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Brain", available: allValid), "brain.head.profile")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Gamepad2", available: allValid), "gamecontroller.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Users", available: allValid), "person.2.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Flame", available: allValid), "flame.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("HeartPulse", available: allValid), "heart.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Briefcase", available: allValid), "briefcase.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Utensils", available: allValid), "fork.knife")
        XCTAssertEqual(ScheduleHabitIcon.resolve("BookOpen", available: allValid), "book.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("GraduationCap", available: allValid), "graduationcap.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Shirt", available: allValid), "tshirt.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Footprints", available: allValid), "figure.walk")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Moon", available: allValid), "moon.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Coffee", available: allValid), "cup.and.saucer.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Zap", available: allValid), "bolt.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Smile", available: allValid), "face.smiling")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Sparkles", available: allValid), "sparkles")
    }

    func testExistingSFSymbolNamesArePreserved() {
        for symbol in ["drop.fill", "figure.run", "shower.fill", "target", "book.fill",
                       "moon.fill", "cup.and.saucer.fill", "heart.fill", "dumbbell.fill",
                       "figure.walk", "leaf.fill", "sparkles", "brain.head.profile",
                       "fork.knife", "briefcase.fill", "list.bullet.clipboard"] {
            XCTAssertEqual(
                ScheduleHabitIcon.resolve(symbol, available: allValid),
                symbol,
                "Valid SF Symbol should be preserved"
            )
        }
    }

    func testUnknownOrUnavailableIconFallsBackSafely() {
        // Unknown SF Symbol name should never be returned to Image(systemName:).
        XCTAssertEqual(
            ScheduleHabitIcon.resolve("NotARealSymbol", available: { $0 == "drop.fill" }),
            "drop.fill"
        )
        // Mapped symbol unavailable on current OS falls back to default.
        XCTAssertEqual(
            ScheduleHabitIcon.resolve("Target", available: onlyDrop),
            "drop.fill"
        )
        // Empty or nil values fall back to default.
        XCTAssertEqual(ScheduleHabitIcon.resolve(nil, available: allValid), "drop.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("   ", available: allValid), "drop.fill")
    }

    func testResolvedIconsExistOnCurrentSystem() {
        // Uses the real platform symbol lookup to guard against typos.
        XCTAssertEqual(ScheduleHabitIcon.resolve("Target"), "target")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Droplets"), "drop.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Dumbbell"), "dumbbell.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("BookOpen"), "book.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Coffee"), "cup.and.saucer.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Zap"), "bolt.fill")
        XCTAssertEqual(ScheduleHabitIcon.resolve("Moonshot"), ScheduleHabitIcon.fallbackSymbol)
    }

    func testCandidateSymbolsAreDeduplicatedAndOrdered() {
        XCTAssertEqual(
            ScheduleHabitIcon.candidateSymbols(for: "target"),
            ["target"]
        )
        XCTAssertEqual(
            ScheduleHabitIcon.candidateSymbols(for: "Target"),
            ["target", "Target"]
        )
        XCTAssertEqual(
            ScheduleHabitIcon.candidateSymbols(for: "  Droplets  "),
            ["drop.fill", "Droplets"]
        )
    }
}
