import Foundation

/// Shared contract between the host app and the Focus widget extension.
///
/// A widget extension runs in its own process and cannot read the app's
/// `AuthSession`, Keychain, or caches. The app writes a small, display-ready
/// snapshot into the App Group container after each schedule fetch and asks
/// WidgetKit to reload; the widget only ever reads. No credentials reach the
/// extension.
public enum FocusWidgetShared {
    /// Must match the App Group capability enabled for both targets.
    public static let appGroupID = "group.com.productivityos.app"

    /// `UserDefaults` key holding the encoded schedule snapshot.
    public static let snapshotKey = "focusWidget.scheduleSnapshot"

    /// Legacy key used by the previous task-based snapshot. Removed on clear so
    /// old task data never lingers in the App Group container.
    public static let legacyTasksSnapshotKey = "focusWidget.tasksSnapshot"

    /// `WidgetConfiguration.kind` for the Home Screen widget. Shared so the app
    /// can target `WidgetCenter.reloadTimelines(ofKind:)` at it.
    public static let kind = "FocusHomeWidget"
}

// MARK: - Time helpers

/// Pure, Foundation-only clock helpers shared by the app and the widget.
public enum FocusWidgetTime {
    /// Parses a schedule time string (`"HH:mm"`, `"H:mm"`, optionally with
    /// AM/PM) into minutes since local midnight.
    public static func minutes(from raw: String) -> Int? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }

        var text = trimmed.uppercased()
        var meridiem: Bool?
        if text.hasSuffix("AM") {
            meridiem = false
            text = String(text.dropLast(2)).trimmingCharacters(in: .whitespaces)
        } else if text.hasSuffix("PM") {
            meridiem = true
            text = String(text.dropLast(2)).trimmingCharacters(in: .whitespaces)
        }

        let parts = text.split(separator: ":").map { String($0) }
        guard parts.count >= 2,
              let rawHour = Int(parts[0].trimmingCharacters(in: .whitespaces)),
              let minute = Int(parts[1].trimmingCharacters(in: .whitespaces).prefix(2)),
              minute >= 0, minute <= 59 else {
            return nil
        }

        var hour = rawHour
        if let meridiem {
            guard rawHour >= 1, rawHour <= 12 else { return nil }
            if meridiem {
                hour = rawHour == 12 ? 12 : rawHour + 12
            } else {
                hour = rawHour == 12 ? 0 : rawHour
            }
        }

        guard hour >= 0, hour <= 23 else { return nil }
        return hour * 60 + minute
    }

    /// Formats minutes since midnight as a 12-hour label, e.g. `"3:30 PM"`.
    public static func timeLabel(minutes: Int) -> String {
        let parts = clockParts(minutes)
        return String(format: "%d:%02d %@", parts.hour, parts.minute, parts.period)
    }

    /// Computes the near-time window containing `minuteOfDay`.
    ///
    /// The window is anchored to the current clock hour with a brief lookback
    /// (`min(60, duration - 60)` minutes) so it always contains "now" while
    /// still showing the routines that just started. With the default
    /// three-hour window, 3:49 belongs to the `2–5` window.
    public static func window(
        containing minuteOfDay: Int,
        slotMinutes: Int
    ) -> (startMinute: Int, endMinute: Int) {
        let clampedMinute = min(max(minuteOfDay, 0), 24 * 60 - 1)
        let duration = max(60, min(slotMinutes, 12 * 60))
        let lookback = min(60, duration - 60)
        let hourStart = (clampedMinute / 60) * 60
        let start = max(0, hourStart - lookback)
        return (start, start + duration)
    }

    /// Compact range label, e.g. `"2–4 PM"` or `"11 AM–1 PM"`.
    public static func rangeLabel(startMinute: Int, endMinute: Int) -> String {
        let start = compactParts(startMinute)
        let end = compactParts(endMinute)
        if start.period == end.period {
            return "\(start.text)–\(end.text) \(start.period)"
        }
        return "\(start.text) \(start.period)–\(end.text) \(end.period)"
    }

    private static func clockParts(_ minutes: Int) -> (hour: Int, minute: Int, period: String) {
        let normalized = ((minutes % (24 * 60)) + (24 * 60)) % (24 * 60)
        let hour24 = normalized / 60
        let minute = normalized % 60
        let period = hour24 < 12 ? "AM" : "PM"
        let hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12
        return (hour12, minute, period)
    }

    private static func compactParts(_ minutes: Int) -> (text: String, period: String) {
        let parts = clockParts(minutes)
        if parts.minute == 0 {
            return ("\(parts.hour)", parts.period)
        }
        return (String(format: "%d:%02d", parts.hour, parts.minute), parts.period)
    }
}

/// Local-calendar date helpers shared by both targets.
public enum FocusWidgetDate {
    public static func dayString(_ date: Date, calendar: Calendar = .current) -> String {
        let components = calendar.dateComponents([.year, .month, .day], from: date)
        return String(
            format: "%04d-%02d-%02d",
            components.year ?? 1970,
            components.month ?? 1,
            components.day ?? 1
        )
    }

    public static func minuteOfDay(_ date: Date, calendar: Calendar = .current) -> Int {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        return (components.hour ?? 0) * 60 + (components.minute ?? 0)
    }
}

// MARK: - Schedule snapshot models

public enum FocusWidgetScheduleKind: String, Codable, Sendable, Hashable {
    case anchor
    case habit
    case task
    case recharge
}

public enum FocusWidgetScheduleStatus: String, Sendable, Equatable {
    case current
    case upcoming
    case completed
    case past
}

/// One display-ready schedule row for the Home Screen widget. Deliberately
/// flat and free of app types so both targets can compile this file unchanged.
public struct FocusWidgetScheduleItem: Codable, Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String?
    /// Local 24-hour start time, e.g. `"15:30"`.
    public let startTime: String
    public let durationMinutes: Int?
    public let kind: FocusWidgetScheduleKind
    public let isCompleted: Bool
    public let phase: String?

    public init(
        id: String,
        title: String,
        subtitle: String? = nil,
        startTime: String,
        durationMinutes: Int? = nil,
        kind: FocusWidgetScheduleKind = .habit,
        isCompleted: Bool = false,
        phase: String? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.startTime = startTime
        self.durationMinutes = durationMinutes
        self.kind = kind
        self.isCompleted = isCompleted
        self.phase = phase
    }

    public var startMinute: Int? {
        FocusWidgetTime.minutes(from: startTime)
    }

    public var endMinute: Int? {
        guard let start = startMinute else { return nil }
        return start + max(durationMinutes ?? 0, 0)
    }

    public var timeLabel: String {
        guard let start = startMinute else { return startTime }
        return FocusWidgetTime.timeLabel(minutes: start)
    }

    /// Returns the row status relative to `date` in the supplied calendar.
    public func status(at date: Date, calendar: Calendar = .current) -> FocusWidgetScheduleStatus {
        if isCompleted { return .completed }
        guard let start = startMinute else { return .upcoming }
        let nowMinute = FocusWidgetDate.minuteOfDay(date, calendar: calendar)
        if nowMinute < start { return .upcoming }
        let duration = max(durationMinutes ?? 0, 0)
        if duration > 0 {
            return nowMinute < start + duration ? .current : .past
        }
        return nowMinute == start ? .current : .past
    }

    /// Static content for the widget gallery / placeholder so the widget looks
    /// alive before the app has synced anything.
    public static let placeholders: [FocusWidgetScheduleItem] = [
        FocusWidgetScheduleItem(
            id: "placeholder-1",
            title: "Deep work block",
            subtitle: "Protected focus",
            startTime: "15:00",
            durationMinutes: 90,
            kind: .task,
            isCompleted: false,
            phase: "deep-focus"
        ),
        FocusWidgetScheduleItem(
            id: "placeholder-2",
            title: "Hydration walk",
            subtitle: "Step away and reset",
            startTime: "15:30",
            durationMinutes: 15,
            kind: .recharge,
            isCompleted: false,
            phase: "afternoon"
        ),
        FocusWidgetScheduleItem(
            id: "placeholder-3",
            title: "Afternoon routine",
            subtitle: "Daily habit",
            startTime: "16:00",
            durationMinutes: 30,
            kind: .habit,
            isCompleted: false,
            phase: "afternoon"
        ),
    ]
}

// MARK: - Near-time selection

/// What the widget should render for a given moment: the routines near now
/// plus the label of the window they came from.
public struct FocusWidgetScheduleSelection: Sendable, Equatable {
    public let windowStartMinute: Int
    public let windowEndMinute: Int
    public let rangeLabel: String
    public let items: [FocusWidgetScheduleItem]
    /// `true` when the current window had no active/upcoming routines and the
    /// widget fell back to the next upcoming routines later in the day.
    public let isFallback: Bool

    public init(
        windowStartMinute: Int,
        windowEndMinute: Int,
        rangeLabel: String,
        items: [FocusWidgetScheduleItem],
        isFallback: Bool
    ) {
        self.windowStartMinute = windowStartMinute
        self.windowEndMinute = windowEndMinute
        self.rangeLabel = rangeLabel
        self.items = items
        self.isFallback = isFallback
    }

    public var headerLabel: String {
        isFallback ? "UP NEXT" : rangeLabel
    }
}

/// Deterministic selection of the routines worth showing at a point in time.
public enum FocusWidgetScheduleSelector {
    private struct TimedItem {
        let item: FocusWidgetScheduleItem
        let start: Int
        let end: Int
        let index: Int

        var hasDuration: Bool { end > start }
    }

    public static func select(
        items: [FocusWidgetScheduleItem],
        at now: Date,
        calendar: Calendar = .current,
        slotMinutes: Int = FocusWidgetSnapshot.defaultWindowSlotMinutes,
        maxItems: Int = FocusWidgetSnapshot.maxItems
    ) -> FocusWidgetScheduleSelection {
        let nowMinute = FocusWidgetDate.minuteOfDay(now, calendar: calendar)
        let window = FocusWidgetTime.window(containing: nowMinute, slotMinutes: slotMinutes)
        let rangeLabel = FocusWidgetTime.rangeLabel(
            startMinute: window.startMinute,
            endMinute: window.endMinute
        )

        let parsed = items.enumerated().compactMap { index, item -> TimedItem? in
            guard let start = item.startMinute else { return nil }
            let duration = max(item.durationMinutes ?? 0, 0)
            return TimedItem(item: item, start: start, end: start + duration, index: index)
        }.sorted { lhs, rhs in
            if lhs.start != rhs.start { return lhs.start < rhs.start }
            return lhs.index < rhs.index
        }

        let inWindow = parsed.filter { entry in
            if entry.hasDuration {
                return entry.start < window.endMinute && entry.end > window.startMinute
            }
            return entry.start >= window.startMinute && entry.start < window.endMinute
        }

        let ongoing = inWindow.filter { entry in
            guard !entry.item.isCompleted else { return false }
            if entry.hasDuration {
                return entry.start <= nowMinute && nowMinute < entry.end
            }
            return entry.start == nowMinute
        }
        let upcomingInWindow = inWindow.filter { entry in
            !entry.item.isCompleted && entry.start > nowMinute
        }

        let focus = ongoing + upcomingInWindow
        if !focus.isEmpty {
            var chosen = focus
            if chosen.count < maxItems {
                chosen += inWindow.filter { $0.item.isCompleted }
            }
            let selected = dedupe(chosen).sorted(by: timedOrder).prefix(maxItems).map(\.item)
            return FocusWidgetScheduleSelection(
                windowStartMinute: window.startMinute,
                windowEndMinute: window.endMinute,
                rangeLabel: rangeLabel,
                items: Array(selected),
                isFallback: false
            )
        }

        // Nothing active or upcoming in the current block: look forward to the
        // next routines so the widget still answers "what should I do next?".
        let nextUpcoming = parsed.filter { entry in
            entry.start > nowMinute && !entry.item.isCompleted
        }
        if !nextUpcoming.isEmpty {
            return FocusWidgetScheduleSelection(
                windowStartMinute: window.startMinute,
                windowEndMinute: window.endMinute,
                rangeLabel: rangeLabel,
                items: Array(nextUpcoming.prefix(maxItems).map(\.item)),
                isFallback: true
            )
        }

        // Everything ahead is done: keep showing the completed routines from
        // the current window (if any) so the widget still reflects the day.
        let completedInWindow = inWindow.filter { $0.item.isCompleted }
        if !completedInWindow.isEmpty {
            return FocusWidgetScheduleSelection(
                windowStartMinute: window.startMinute,
                windowEndMinute: window.endMinute,
                rangeLabel: rangeLabel,
                items: Array(completedInWindow.suffix(maxItems).map(\.item)),
                isFallback: false
            )
        }

        return FocusWidgetScheduleSelection(
            windowStartMinute: window.startMinute,
            windowEndMinute: window.endMinute,
            rangeLabel: rangeLabel,
            items: [],
            isFallback: false
        )
    }

    private static func timedOrder(_ lhs: TimedItem, _ rhs: TimedItem) -> Bool {
        if lhs.start != rhs.start { return lhs.start < rhs.start }
        return lhs.index < rhs.index
    }

    private static func dedupe(_ entries: [TimedItem]) -> [TimedItem] {
        var seen = Set<String>()
        var result: [TimedItem] = []
        for entry in entries where seen.insert(entry.item.id).inserted {
            result.append(entry)
        }
        return result
    }
}

/// The payload the app writes and the widget reads. A decode failure is treated
/// as "no data" by the widget, so upgrading from the old task snapshot degrades
/// to the sync prompt until the app publishes the first schedule snapshot.
public struct FocusWidgetSnapshot: Codable, Sendable, Equatable {
    /// Schedule day in `"yyyy-MM-dd"` local time.
    public let date: String
    public let items: [FocusWidgetScheduleItem]
    public let updatedAt: Date
    /// Near-time window size used by the selector (defaults to 3 hours).
    public let windowSlotMinutes: Int

    public static let maxItems = 3
    public static let defaultWindowSlotMinutes = 180

    public init(
        date: String,
        items: [FocusWidgetScheduleItem],
        updatedAt: Date = Date(),
        windowSlotMinutes: Int = FocusWidgetSnapshot.defaultWindowSlotMinutes
    ) {
        self.date = date
        self.items = items
        self.updatedAt = updatedAt
        self.windowSlotMinutes = windowSlotMinutes
    }

    public func isForDay(containing date: Date, calendar: Calendar = .current) -> Bool {
        self.date == FocusWidgetDate.dayString(date, calendar: calendar)
    }

    public func selection(
        at now: Date,
        calendar: Calendar = .current
    ) -> FocusWidgetScheduleSelection {
        FocusWidgetScheduleSelector.select(
            items: items,
            at: now,
            calendar: calendar,
            slotMinutes: windowSlotMinutes,
            maxItems: Self.maxItems
        )
    }

    /// Future instants when the widget's visible content may change (window
    /// boundaries and routine start/end times) so the timeline can advance
    /// without requiring the app to reopen.
    ///
    /// The window size is controlled by `windowSlotMinutes` (3 hours by default).
    public func timelineDates(
        from now: Date,
        calendar: Calendar = .current,
        maxEntries: Int = 16
    ) -> [Date] {
        guard maxEntries > 0 else { return [] }
        let dayStart = calendar.startOfDay(for: now)
        guard let nextDay = calendar.date(byAdding: .day, value: 1, to: dayStart) else {
            return []
        }

        var candidates: [Date] = []
        // The window anchor advances whenever the clock hour changes.
        var minute = 0
        while minute <= 24 * 60 {
            if let boundary = calendar.date(byAdding: .minute, value: minute, to: dayStart),
               boundary > now, boundary <= nextDay {
                candidates.append(boundary)
            }
            minute += 60
        }

        for item in items {
            guard let start = item.startMinute else { continue }
            if let startDate = calendar.date(byAdding: .minute, value: start, to: dayStart),
               startDate > now, startDate <= nextDay {
                candidates.append(startDate)
            }
            let duration = max(item.durationMinutes ?? 0, 0)
            if duration > 0,
               let endDate = calendar.date(byAdding: .minute, value: start + duration, to: dayStart),
               endDate > now, endDate <= nextDay {
                candidates.append(endDate)
            }
        }

        if nextDay > now {
            candidates.append(nextDay)
        }

        var unique: [Date] = []
        for date in candidates.sorted() {
            if let last = unique.last, abs(date.timeIntervalSince(last)) < 1 {
                continue
            }
            unique.append(date)
        }

        return Array(unique.prefix(maxEntries))
    }

    // MARK: - Shared storage

    public static var defaults: UserDefaults? {
        get {
            customDefaults ?? UserDefaults(suiteName: FocusWidgetShared.appGroupID)
        }
        set {
            customDefaults = newValue
        }
    }
    private static var customDefaults: UserDefaults?

    /// Reads the latest snapshot, or `nil` when the app has never synced.
    public static func load() -> FocusWidgetSnapshot? {
        guard let data = defaults?.data(forKey: FocusWidgetShared.snapshotKey) else { return nil }
        return try? JSONDecoder().decode(FocusWidgetSnapshot.self, from: data)
    }

    /// Persists the snapshot for the widget to read.
    public func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        Self.defaults?.set(data, forKey: FocusWidgetShared.snapshotKey)
    }

    /// Removes the snapshot (e.g. on logout) so the widget stops showing a
    /// previous user's schedule.
    public static func clear() {
        defaults?.removeObject(forKey: FocusWidgetShared.snapshotKey)
        defaults?.removeObject(forKey: FocusWidgetShared.legacyTasksSnapshotKey)
    }
}
