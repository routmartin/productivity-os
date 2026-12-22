import Foundation

/// A calm, inspiring quote curated for daily reflection in the Profile tab.
public struct DailyQuote: Identifiable, Equatable, Sendable {
    public let id: Int
    public let text: String
    public let author: String

    public init(id: Int, text: String, author: String) {
        self.id = id
        self.text = text
        self.author = author
    }

    /// Curated collection of quotes about craft, focus, clarity, presence, and steady progress.
    public static let library: [DailyQuote] = [
        DailyQuote(
            id: 1,
            text: "How we spend our days is, of course, how we spend our lives.",
            author: "Annie Dillard"
        ),
        DailyQuote(
            id: 2,
            text: "Simplicity is about subtracting the obvious and adding the meaningful.",
            author: "John Maeda"
        ),
        DailyQuote(
            id: 3,
            text: "Concentrate all your thoughts upon the work at hand. The sun's rays do not burn until brought to a focus.",
            author: "Alexander Graham Bell"
        ),
        DailyQuote(
            id: 4,
            text: "It is not that we have a short time to live, but that we waste a lot of it.",
            author: "Seneca"
        ),
        DailyQuote(
            id: 5,
            text: "Small deeds done are better than great deeds planned.",
            author: "Peter Marshall"
        ),
        DailyQuote(
            id: 6,
            text: "Clarity about what matters provides clarity about what does not.",
            author: "Cal Newport"
        ),
        DailyQuote(
            id: 7,
            text: "We are what we repeatedly do. Excellence, then, is not an act, but a habit.",
            author: "Will Durant"
        ),
        DailyQuote(
            id: 8,
            text: "Do less, with more presence, and let the pace be sustainable.",
            author: "Oliver Burkeman"
        ),
        DailyQuote(
            id: 9,
            text: "Attention is the rarest and purest form of generosity.",
            author: "Simone Weil"
        ),
        DailyQuote(
            id: 10,
            text: "Little by little, one travels far.",
            author: "J.R.R. Tolkien"
        ),
        DailyQuote(
            id: 11,
            text: "The details are not the details. They make the design.",
            author: "Charles Eames"
        ),
        DailyQuote(
            id: 12,
            text: "Nature does not hurry, yet everything is accomplished.",
            author: "Lao Tzu"
        ),
        DailyQuote(
            id: 13,
            text: "You do not rise to the level of your goals. You fall to the level of your systems.",
            author: "James Clear"
        ),
        DailyQuote(
            id: 14,
            text: "Be regular and orderly in your life, so that you may be violent and original in your work.",
            author: "Gustave Flaubert"
        ),
        DailyQuote(
            id: 15,
            text: "One thing at a time. Most important thing first. Start now.",
            author: "Gary Keller"
        ),
        DailyQuote(
            id: 16,
            text: "Quiet the mind, and the soul will speak.",
            author: "Ma Jaya Sati Bhagavati"
        )
    ]

    /// Deterministically selects a quote for the given calendar day.
    public static func quote(for date: Date = Date(), calendar: Calendar = .current) -> DailyQuote {
        guard !library.isEmpty else {
            return DailyQuote(id: 0, text: "Begin where you are.", author: "Arthur Ashe")
        }

        let targetDay = calendar.startOfDay(for: date)
        let referenceComponents = DateComponents(year: 2024, month: 1, day: 1)
        let referenceDay = calendar.date(from: referenceComponents) ?? calendar.startOfDay(for: Date(timeIntervalSince1970: 0))
        let dayOffset = calendar.dateComponents([.day], from: referenceDay, to: targetDay).day ?? 0
        let index = ((dayOffset % library.count) + library.count) % library.count
        return library[index]
    }

    /// Cycles to the next quote in the library, wrapping around from the last entry to the first.
    public static func nextQuote(after current: DailyQuote) -> DailyQuote {
        guard !library.isEmpty else { return current }
        guard let currentIndex = library.firstIndex(where: { $0.id == current.id }) else {
            return library[0]
        }
        return library[(currentIndex + 1) % library.count]
    }
}
