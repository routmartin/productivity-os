import ActivityKit
import SwiftUI
import WidgetKit

/// Local color mirror of `AppColors` focus tokens. Kept literal so the widget
/// extension does not need to compile the app's design system.
enum FocusWidgetColors {
    static let canvas = Color(red: 8 / 255, green: 7 / 255, blue: 26 / 255)
    static let surface = Color(red: 18 / 255, green: 16 / 255, blue: 43 / 255)
    static let accent = Color(red: 108 / 255, green: 71 / 255, blue: 255 / 255)
    static let success = Color(red: 52 / 255, green: 211 / 255, blue: 153 / 255)
    static let secondaryText = Color.white.opacity(0.62)

    static let divider = Color.white.opacity(0.08)

    static let priorityHighBackground = Color(red: 254 / 255, green: 228 / 255, blue: 226 / 255)
    static let priorityHighText = Color(red: 217 / 255, green: 45 / 255, blue: 32 / 255)
    static let priorityMediumBackground = Color(red: 254 / 255, green: 240 / 255, blue: 199 / 255)
    static let priorityMediumText = Color(red: 181 / 255, green: 71 / 255, blue: 8 / 255)
    static let priorityLowBackground = Color(red: 224 / 255, green: 242 / 255, blue: 254 / 255)
    static let priorityLowText = Color(red: 2 / 255, green: 106 / 255, blue: 162 / 255)
}

struct FocusLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FocusActivityAttributes.self) { context in
            FocusLockScreenView(context: context)
                .activityBackgroundTint(FocusWidgetColors.canvas)
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label {
                        Text(context.attributes.projectName ?? "Focus")
                            .font(.caption2)
                            .lineLimit(1)
                    } icon: {
                        Image(systemName: "timer")
                    }
                    .foregroundStyle(.white)
                }

                DynamicIslandExpandedRegion(.trailing) {
                    FocusTimerText(state: context.state, size: 20)
                }

                DynamicIslandExpandedRegion(.center) {
                    Text(context.attributes.taskTitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                }

                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 6) {
                        FocusProgressView(state: context.state)
                        if context.state.isPaused {
                            Text("PAUSED")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(FocusWidgetColors.secondaryText)
                        }
                    }
                }
            } compactLeading: {
                Image(systemName: context.state.isPaused ? "pause.fill" : "timer")
                    .foregroundStyle(FocusWidgetColors.accent)
            } compactTrailing: {
                FocusTimerText(state: context.state, size: 15)
            } minimal: {
                Image(systemName: context.state.isPaused ? "pause.fill" : "timer")
                    .foregroundStyle(FocusWidgetColors.accent)
            }
            .widgetURL(URL(string: "productivityos://focus"))
            .keylineTint(FocusWidgetColors.accent)
        }
    }
}

// MARK: - Lock Screen

private struct FocusLockScreenView: View {
    let context: ActivityViewContext<FocusActivityAttributes>

    private var state: FocusActivityAttributes.ContentState { context.state }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: state.isPaused ? "pause.circle.fill" : "timer")
                    .font(.title2)
                    .foregroundStyle(FocusWidgetColors.accent)

                VStack(alignment: .leading, spacing: 2) {
                    Text(context.attributes.taskTitle)
                        .font(.headline)
                        .foregroundStyle(.white)
                        .lineLimit(2)
                    Text(statusLabel)
                        .font(.caption)
                        .foregroundStyle(FocusWidgetColors.secondaryText)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                FocusTimerText(state: state, size: 34)
            }

            FocusProgressView(state: state)
        }
        .padding(16)
    }

    private var statusLabel: String {
        if state.isPaused { return "Paused" }
        if let project = context.attributes.projectName { return project }
        return "Focus session"
    }
}

// MARK: - Shared pieces

private struct FocusTimerText: View {
    let state: FocusActivityAttributes.ContentState
    let size: CGFloat

    var body: some View {
        Group {
            if state.isPaused {
                Text(FocusActivityClock.text(seconds: frozenSeconds))
            } else if let end = state.timerEndDate {
                Text(timerInterval: state.timerStartDate...end, countsDown: true)
            } else {
                Text(
                    timerInterval: state.timerStartDate...state.timerStartDate.addingTimeInterval(24 * 3600),
                    countsDown: false
                )
            }
        }
        .font(.system(size: size, weight: .semibold, design: .rounded))
        .monospacedDigit()
        .foregroundStyle(.white)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }

    private var frozenSeconds: Int {
        state.pausedRemainingSeconds ?? state.pausedElapsedSeconds ?? 0
    }
}

private struct FocusProgressView: View {
    let state: FocusActivityAttributes.ContentState

    var body: some View {
        Group {
            if state.isPaused {
                ProgressView(value: pausedProgress)
            } else if let end = state.timerEndDate {
                ProgressView(timerInterval: state.timerStartDate...end, countsDown: true)
            } else {
                ProgressView(
                    timerInterval: state.timerStartDate...state.timerStartDate.addingTimeInterval(3600),
                    countsDown: false
                )
            }
        }
        .tint(FocusWidgetColors.accent)
    }

    private var pausedProgress: Double {
        guard let total = state.totalDurationSeconds, total > 0 else {
            let elapsed = state.pausedElapsedSeconds ?? 0
            return Double(elapsed % 3600) / 3600.0
        }
        let remaining = state.pausedRemainingSeconds ?? total
        return Double(total - remaining) / Double(total)
    }
}

// MARK: - Home Screen widget

/// Home Screen widget showing the routines nearest the current time.
///
/// It renders a schedule snapshot the app writes to the shared App Group
/// container (`FocusWidgetShared`) — the extension never fetches or
/// authenticates on its own. Selection happens at render time from the entry
/// date, so a single app sync produces a timeline that shifts through the day.
struct FocusHomeWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: FocusHomeWidget.kind, provider: FocusHomeWidgetProvider()) { entry in
            FocusHomeWidgetView(
                date: entry.date,
                selection: entry.selection,
                updatedAt: entry.updatedAt,
                isStale: entry.isStale
            )
            .containerBackground(FocusWidgetColors.canvas, for: .widget)
        }
        .configurationDisplayName("Schedule")
        .description("Your near-time routines at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }

    static let kind = FocusWidgetShared.kind
}

struct FocusHomeWidgetEntry: TimelineEntry {
    let date: Date
    let selection: FocusWidgetScheduleSelection?
    let updatedAt: Date?
    let isStale: Bool

    var hasSynced: Bool { updatedAt != nil }
}

struct FocusHomeWidgetProvider: TimelineProvider {
    private static let previewSelection = FocusWidgetScheduleSelection(
        windowStartMinute: 14 * 60,
        windowEndMinute: 17 * 60,
        rangeLabel: "2–5 PM",
        items: FocusWidgetScheduleItem.placeholders,
        isFallback: false
    )

    func placeholder(in context: Context) -> FocusHomeWidgetEntry {
        FocusHomeWidgetEntry(
            date: Date(),
            selection: Self.previewSelection,
            updatedAt: Date(),
            isStale: false
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (FocusHomeWidgetEntry) -> Void) {
        let now = Date()
        if context.isPreview {
            completion(FocusHomeWidgetEntry(
                date: now,
                selection: Self.previewSelection,
                updatedAt: now,
                isStale: false
            ))
            return
        }
        let snapshot = FocusWidgetSnapshot.load()
        let stale = snapshot.map { !$0.isForDay(containing: now) } ?? false
        completion(entry(snapshot: snapshot, now: now, stale: stale))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FocusHomeWidgetEntry>) -> Void) {
        let now = Date()
        guard let snapshot = FocusWidgetSnapshot.load() else {
            completion(Timeline(
                entries: [FocusHomeWidgetEntry(date: now, selection: nil, updatedAt: nil, isStale: false)],
                policy: .never
            ))
            return
        }

        let stale = !snapshot.isForDay(containing: now)
        if stale {
            completion(Timeline(
                entries: [FocusHomeWidgetEntry(date: now, selection: nil, updatedAt: snapshot.updatedAt, isStale: true)],
                policy: .never
            ))
            return
        }

        let dates = [now] + snapshot.timelineDates(from: now)
        let entries = dates.map { entry(snapshot: snapshot, now: $0, stale: false) }
        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func entry(
        snapshot: FocusWidgetSnapshot?,
        now: Date,
        stale: Bool
    ) -> FocusHomeWidgetEntry {
        guard let snapshot else {
            return FocusHomeWidgetEntry(date: now, selection: nil, updatedAt: nil, isStale: false)
        }
        let selection = stale ? nil : snapshot.selection(at: now)
        return FocusHomeWidgetEntry(
            date: now,
            selection: selection,
            updatedAt: snapshot.updatedAt,
            isStale: stale
        )
    }
}

private struct FocusHomeWidgetView: View {
    @Environment(\.widgetFamily) private var family

    let date: Date
    let selection: FocusWidgetScheduleSelection?
    let updatedAt: Date?
    let isStale: Bool

    private var visibleItems: [FocusWidgetScheduleItem] {
        Array((selection?.items ?? []).prefix(family == .systemSmall ? 1 : FocusWidgetSnapshot.maxItems))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            header
            if visibleItems.isEmpty {
                emptyState
            } else {
                VStack(spacing: 2) {
                    ForEach(Array(visibleItems.enumerated()), id: \.element.id) { index, item in
                        FocusWidgetScheduleRow(
                            item: item,
                            now: date,
                            compact: family == .systemSmall
                        )
                        if index < visibleItems.count - 1 {
                            Divider().overlay(FocusWidgetColors.divider)
                        }
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .widgetURL(URL(string: "productivityos://schedule"))
    }

    private var header: some View {
        HStack(spacing: 5) {
            Image(systemName: "clock.fill")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(FocusWidgetColors.accent)
            Text("SCHEDULE")
                .font(.system(size: 11, weight: .bold))
                .tracking(1.0)
                .foregroundStyle(FocusWidgetColors.secondaryText)
            Spacer(minLength: 4)
            if let label = selection?.headerLabel {
                Text(label)
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(FocusWidgetColors.accent.opacity(0.28)))
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
            }
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 3) {
            Spacer(minLength: 0)
            Text(emptyTitle)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
            Text(emptyDetail)
                .font(.system(size: 10))
                .foregroundStyle(FocusWidgetColors.secondaryText)
                .lineLimit(2)
            Spacer(minLength: 0)
        }
    }

    private var emptyTitle: String {
        if updatedAt == nil { return "Open the app to sync" }
        if isStale { return "Open app to sync today" }
        return "Nothing near now"
    }

    private var emptyDetail: String {
        if updatedAt == nil { return "Your routine will show up here." }
        if isStale { return "Showing a previous day's schedule." }
        return "Enjoy the gap or check the app."
    }
}

// MARK: - Schedule row

private extension FocusWidgetScheduleKind {
    var iconName: String {
        switch self {
        case .anchor: return "sunrise.fill"
        case .habit: return "checkmark.seal.fill"
        case .task: return "flag.fill"
        case .recharge: return "bolt.fill"
        }
    }

    var tint: Color {
        switch self {
        case .anchor: return Color(red: 250 / 255, green: 204 / 255, blue: 21 / 255)
        case .habit: return FocusWidgetColors.accent
        case .task: return Color(red: 251 / 255, green: 146 / 255, blue: 60 / 255)
        case .recharge: return Color(red: 56 / 255, green: 189 / 255, blue: 248 / 255)
        }
    }
}

/// Clean, single-line schedule row for the widget. Uses the local color mirror
/// so the extension stays independent from the app's design system.
private struct FocusWidgetScheduleRow: View {
    let item: FocusWidgetScheduleItem
    let now: Date
    let compact: Bool

    private var status: FocusWidgetScheduleStatus {
        item.status(at: now)
    }

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(badgeBackground)
                    .frame(width: 24, height: 24)
                Image(systemName: status == .completed ? "checkmark" : item.kind.iconName)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(status == .completed ? FocusWidgetColors.success : item.kind.tint)
            }

            VStack(alignment: .leading, spacing: 1) {
                Text(item.title)
                    .font(.system(size: compact ? 12 : 11.5, weight: .semibold))
                    .foregroundStyle(status == .completed ? FocusWidgetColors.secondaryText : .white)
                    .strikethrough(status == .completed, color: FocusWidgetColors.secondaryText)
                    .lineLimit(compact ? 2 : 1)
                    .minimumScaleFactor(0.85)
                if !compact, let subtitle = item.subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(FocusWidgetColors.secondaryText)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            trailing
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 5)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(status == .current ? FocusWidgetColors.accent.opacity(0.18) : Color.clear)
        )
    }

    @ViewBuilder
    private var trailing: some View {
        if status == .current {
            Text("NOW")
                .font(.system(size: 8, weight: .bold))
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(Capsule().fill(FocusWidgetColors.accent))
                .foregroundStyle(.white)
        } else if status == .completed {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(FocusWidgetColors.success)
        } else {
            Text(item.timeLabel)
                .font(.system(size: 9, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(FocusWidgetColors.secondaryText)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
    }

    private var badgeBackground: Color {
        if status == .completed {
            return FocusWidgetColors.success.opacity(0.16)
        }
        return item.kind.tint.opacity(0.18)
    }
}
