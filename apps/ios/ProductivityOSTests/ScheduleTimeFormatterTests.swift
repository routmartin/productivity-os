import XCTest
@testable import ProductivityOS

final class ScheduleTimeFormatterTests: XCTestCase {

    // MARK: - formatTo12Hour Tests

    func testMorningTimes() {
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("06:20"), "6:20 AM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("09:00"), "9:00 AM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("00:00"), "12:00 AM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("0:00"), "12:00 AM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("01:15"), "1:15 AM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("11:59"), "11:59 AM")
    }

    func testNoonAndAfternoonTimes() {
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("12:00"), "12:00 PM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("12:30"), "12:30 PM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("13:00"), "1:00 PM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("14:45"), "2:45 PM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("18:30"), "6:30 PM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("23:20"), "11:20 PM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("23:59"), "11:59 PM")
    }

    func testAlreadyFormattedStringsPreserved() {
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("6:20 AM"), "6:20 AM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("11:20 PM"), "11:20 PM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("12:00 PM"), "12:00 PM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("9:00 am"), "9:00 am")
    }

    func testEdgeCasesAndInvalidInputs() {
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour(nil), "")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour(""), "")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("   "), "")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("invalid"), "invalid")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("25:00"), "25:00")
        XCTAssertEqual(ScheduleTimeFormatter.formatTo12Hour("12:60"), "12:60")
    }

    // MARK: - formatTimeRangeTo12Hour Tests

    func testStandardEnDashTimeRanges() {
        XCTAssertEqual(ScheduleTimeFormatter.formatTimeRangeTo12Hour("06:20 – 10:00"), "6:20 AM – 10:00 AM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTimeRangeTo12Hour("10:00 – 12:00"), "10:00 AM – 12:00 PM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTimeRangeTo12Hour("12:00 – 18:30"), "12:00 PM – 6:30 PM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTimeRangeTo12Hour("20:00 – 23:20"), "8:00 PM – 11:20 PM")
    }

    func testHyphenAndEmDashSeparators() {
        // Hyphen with space
        XCTAssertEqual(ScheduleTimeFormatter.formatTimeRangeTo12Hour("06:30 - 09:00"), "6:30 AM – 9:00 AM")
        // Em-dash with space
        XCTAssertEqual(ScheduleTimeFormatter.formatTimeRangeTo12Hour("09:00 — 12:30"), "9:00 AM – 12:30 PM")
        // Hyphen without space
        XCTAssertEqual(ScheduleTimeFormatter.formatTimeRangeTo12Hour("13:00-14:00"), "1:00 PM – 2:00 PM")
    }

    func testAlreadyFormattedRangePreserved() {
        XCTAssertEqual(ScheduleTimeFormatter.formatTimeRangeTo12Hour("6:20 AM – 10:00 AM"), "6:20 AM – 10:00 AM")
        XCTAssertEqual(ScheduleTimeFormatter.formatTimeRangeTo12Hour("9:00 AM - 12:30 PM"), "9:00 AM – 12:30 PM")
    }

    func testTimeRangeEmptyAndInvalidInputs() {
        XCTAssertEqual(ScheduleTimeFormatter.formatTimeRangeTo12Hour(nil), "")
        XCTAssertEqual(ScheduleTimeFormatter.formatTimeRangeTo12Hour(""), "")
        XCTAssertEqual(ScheduleTimeFormatter.formatTimeRangeTo12Hour("   "), "")
        XCTAssertEqual(ScheduleTimeFormatter.formatTimeRangeTo12Hour("non-standard"), "non-standard")
    }
}
