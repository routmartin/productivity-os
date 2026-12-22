import XCTest
@testable import ProductivityOS

final class DailyQuoteTests: XCTestCase {

    func testLibraryIsNonEmptyAndAllEntriesAreValid() {
        XCTAssertFalse(DailyQuote.library.isEmpty, "DailyQuote.library should not be empty")
        XCTAssertGreaterThanOrEqual(DailyQuote.library.count, 14)

        let ids = DailyQuote.library.map(\.id)
        XCTAssertEqual(Set(ids).count, DailyQuote.library.count, "All quote IDs should be unique")

        for quote in DailyQuote.library {
            XCTAssertFalse(
                quote.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                "Quote \(quote.id) text should not be empty"
            )
            XCTAssertFalse(
                quote.author.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                "Quote \(quote.id) author should not be empty"
            )
        }
    }

    func testQuoteForDateIsDeterministicWithinSameDay() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))

        let morning = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 5, day: 14, hour: 7, minute: 30)))
        let evening = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 5, day: 14, hour: 22, minute: 45)))

        let morningQuote = DailyQuote.quote(for: morning, calendar: calendar)
        let eveningQuote = DailyQuote.quote(for: evening, calendar: calendar)

        XCTAssertEqual(morningQuote, eveningQuote)
        XCTAssertTrue(DailyQuote.library.contains(morningQuote))
    }

    func testQuoteForConsecutiveDaysAdvancesDeterministically() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: 0))

        let dayOne = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 5, day: 14)))
        let dayTwo = try XCTUnwrap(calendar.date(byAdding: .day, value: 1, to: dayOne))

        let firstQuote = DailyQuote.quote(for: dayOne, calendar: calendar)
        let secondQuote = DailyQuote.quote(for: dayTwo, calendar: calendar)

        XCTAssertEqual(secondQuote, DailyQuote.nextQuote(after: firstQuote))
    }

    func testNextQuoteAdvancesAndWrapsAround() throws {
        let library = DailyQuote.library
        XCTAssertGreaterThan(library.count, 1)

        for index in 0..<(library.count - 1) {
            let current = library[index]
            let expectedNext = library[index + 1]
            XCTAssertEqual(DailyQuote.nextQuote(after: current), expectedNext)
        }

        let last = try XCTUnwrap(library.last)
        let first = try XCTUnwrap(library.first)
        XCTAssertEqual(DailyQuote.nextQuote(after: last), first, "nextQuote should wrap from last to first")
    }
}
