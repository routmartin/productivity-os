import XCTest
import SwiftUI
@testable import ProductivityOS

final class AppTypographyTests: XCTestCase {

    func testContainsKhmerDetectsKhmerText() {
        XCTAssertTrue(AppTypography.containsKhmer("ការងារប្រចាំថ្ងៃ"))
        XCTAssertTrue(AppTypography.containsKhmer("Fix ការងារ"))
        // Khmer Symbols block (0x19E0...0x19FF)
        XCTAssertTrue(AppTypography.containsKhmer("\u{19E0}"))
    }

    func testContainsKhmerReturnsFalseForLatinEmptyAndNumeric() {
        XCTAssertFalse(AppTypography.containsKhmer("Deep Work"))
        XCTAssertFalse(AppTypography.containsKhmer(""))
        XCTAssertFalse(AppTypography.containsKhmer("1234567890"))
        XCTAssertFalse(AppTypography.containsKhmer("Task #42 - Review PR"))
    }

    func testAdaptiveLineSpacing() {
        XCTAssertEqual(AppTypography.adaptiveLineSpacing(for: "ការងារប្រចាំថ្ងៃ"), 4)
        XCTAssertEqual(AppTypography.adaptiveLineSpacing(for: "Fix ការងារ"), 4)
        XCTAssertEqual(AppTypography.adaptiveLineSpacing(for: "Deep Work"), 0)
        XCTAssertEqual(AppTypography.adaptiveLineSpacing(for: ""), 0)
    }

    func testAdaptiveTitleReturnsFontForKhmerAndLatin() {
        let khmerFont = AppTypography.adaptiveTitle(for: "ការងារប្រចាំថ្ងៃ")
        let latinFont = AppTypography.adaptiveTitle(for: "Deep Work")
        let customKhmerFont = AppTypography.adaptiveTitle(for: "គម្រោង", size: 12, weight: .medium)
        let customLatinFont = AppTypography.adaptiveTitle(for: "Productivity OS", size: 12, weight: .medium)

        XCTAssertNotEqual(khmerFont, latinFont)
        XCTAssertNotEqual(customKhmerFont, customLatinFont)
        _ = AppTypography.taskTitle
    }
}
