import Foundation

/// Pure domain calculation engine for dynamic bedtime projections (Spec AC-004).
public enum BedtimeCalculator {
    public struct Result: Sendable, Hashable {
        public let overflowMinutes: Int
        public let projectedBedtime: String
        public let targetBedtime: String
        public let isOverflowing: Bool
        public let statusMessage: String

        public init(
            overflowMinutes: Int,
            projectedBedtime: String,
            targetBedtime: String
        ) {
            self.overflowMinutes = overflowMinutes
            self.projectedBedtime = projectedBedtime
            self.targetBedtime = targetBedtime
            self.isOverflowing = overflowMinutes > 0
            if overflowMinutes > 0 {
                self.statusMessage = "Schedule overflow: Bedtime shifts by \(overflowMinutes)m"
            } else {
                self.statusMessage = "On track for \(targetBedtime) bedtime"
            }
        }
    }

    /// Bedtime shifts only when the unfinished habits and tasks, started now,
    /// would end after the target (Spec AC-004). An item whose time slot has
    /// already ended counts as skipped.
    ///
    /// - Parameter nowMinutes: Minutes since midnight, or `nil` when the schedule
    ///   is not today's, which never shows a shift.
    public static func calculate(
        targetBedtime: String = "22:30",
        nodes: [ScheduleNode],
        nowMinutes: Int?
    ) -> Result {
        let remaining = nodes
            .filter { !hasEnded($0, by: nowMinutes) }
            .reduce(0) { $0 + remainingMinutes(of: $1) }

        let parts = targetBedtime.split(separator: ":").compactMap { Int($0) }
        let targetHour = parts.indices.contains(0) ? parts[0] : 22
        let targetMinute = parts.indices.contains(1) ? parts[1] : 30
        let target = targetHour * 60 + targetMinute

        var overflow = 0
        if let nowMinutes, remaining > 0 {
            overflow = max(0, nowMinutes + remaining - target)
        }

        let projected = target + overflow
        let formattedTime = String(format: "%02d:%02d", (projected / 60) % 24, projected % 60)

        return Result(
            overflowMinutes: overflow,
            projectedBedtime: formattedTime,
            targetBedtime: targetBedtime
        )
    }

    /// Items without a readable "HH:mm" time never end.
    private static func hasEnded(_ node: ScheduleNode, by nowMinutes: Int?) -> Bool {
        guard let nowMinutes, let time = node.time ?? node.targetTime else { return false }
        let parts = time.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 2 else { return false }
        return parts[0] * 60 + parts[1] + plannedMinutes(of: node) <= nowMinutes
    }

    private static func plannedMinutes(of node: ScheduleNode) -> Int {
        node.type == .task
            ? node.totalMinutes ?? node.durationMinutes ?? 60
            : node.durationMinutes ?? 15
    }

    private static func remainingMinutes(of node: ScheduleNode) -> Int {
        switch node.type {
        case .habit:
            return (node.completed ?? false) ? 0 : plannedMinutes(of: node)
        case .task:
            return max(0, plannedMinutes(of: node) - (node.completedMinutes ?? 0))
        default:
            return 0
        }
    }
}
