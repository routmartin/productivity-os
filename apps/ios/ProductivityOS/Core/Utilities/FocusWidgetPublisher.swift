import Foundation
import WidgetKit
#if canImport(FocusWidgetShared)
@_exported import FocusWidgetShared
#endif

/// Bridges the app's fetched schedule into the shared widget snapshot.
///
/// The Home Screen widget cannot read the app's authentication, caches, or
/// Keychain. This is the single place that decides what it sees and when it
/// refreshes, so the widget stays a pure reader of `FocusWidgetSnapshot`.
public enum FocusWidgetPublisher {
    /// Maps a schedule graph into flat widget rows. Nodes without a parseable
    /// time cannot be placed on a near-time timeline and are skipped.
    public static func mapSchedule(_ graph: ScheduleGraph) -> [FocusWidgetScheduleItem] {
        let nodes = graph.nodes.enumerated().compactMap { index, node -> (ScheduleNode, Int, Int)? in
            guard let rawTime = node.time ?? node.targetTime,
                  let startMinute = FocusWidgetTime.minutes(from: rawTime) else {
                return nil
            }
            return (node, startMinute, index)
        }.sorted { lhs, rhs in
            if lhs.1 != rhs.1 { return lhs.1 < rhs.1 }
            let lhsOrder = lhs.0.order ?? Int.max
            let rhsOrder = rhs.0.order ?? Int.max
            if lhsOrder != rhsOrder { return lhsOrder < rhsOrder }
            return lhs.2 < rhs.2
        }

        return nodes.map { node, _, _ in
            FocusWidgetScheduleItem(
                id: node.id,
                title: node.title,
                subtitle: node.subtitle ?? node.projectName,
                startTime: node.time ?? node.targetTime ?? "",
                durationMinutes: node.durationMinutes ?? node.totalMinutes,
                kind: kind(from: node.type),
                isCompleted: node.completed ?? false,
                phase: node.phase.rawValue
            )
        }
    }

    /// Builds the snapshot payload without persisting it. Exposed for tests and
    /// previews that need a deterministic snapshot.
    public static func makeSnapshot(
        for graph: ScheduleGraph,
        now: Date = Date(),
        calendar: Calendar = .current,
        windowSlotMinutes: Int = FocusWidgetSnapshot.defaultWindowSlotMinutes
    ) -> FocusWidgetSnapshot {
        let trimmedDate = graph.date.trimmingCharacters(in: .whitespacesAndNewlines)
        let date = isValidISODate(trimmedDate)
            ? trimmedDate
            : FocusWidgetDate.dayString(now, calendar: calendar)
        return FocusWidgetSnapshot(
            date: date,
            items: mapSchedule(graph),
            updatedAt: now,
            windowSlotMinutes: windowSlotMinutes
        )
    }

    /// Persists the schedule snapshot and asks WidgetKit to refresh the Home
    /// Screen widget. The widget itself selects the near-time window at render
    /// time, so the same snapshot updates as the day progresses.
    public static func publish(
        _ graph: ScheduleGraph,
        now: Date = Date(),
        calendar: Calendar = .current
    ) {
        makeSnapshot(for: graph, now: now, calendar: calendar).save()
        WidgetCenter.shared.reloadTimelines(ofKind: FocusWidgetShared.kind)
    }

    /// Clears the snapshot (logout) so the widget never shows a previous
    /// user's schedule.
    public static func clear() {
        FocusWidgetSnapshot.clear()
        WidgetCenter.shared.reloadTimelines(ofKind: FocusWidgetShared.kind)
    }

    private static func kind(from type: ScheduleNodeType) -> FocusWidgetScheduleKind {
        switch type {
        case .anchor: return .anchor
        case .habit: return .habit
        case .task: return .task
        case .recharge: return .recharge
        }
    }

    private static func isValidISODate(_ value: String) -> Bool {
        guard value.count == 10 else { return false }
        let parts = value.split(separator: "-")
        guard parts.count == 3,
              parts[0].count == 4,
              parts[1].count == 2,
              parts[2].count == 2,
              Int(parts[0]) != nil,
              let month = Int(parts[1]), (1...12).contains(month),
              let day = Int(parts[2]), (1...31).contains(day) else {
            return false
        }
        return true
    }
}
