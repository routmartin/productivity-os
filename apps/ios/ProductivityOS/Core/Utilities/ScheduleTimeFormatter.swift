import Foundation

/// Pure Swift thread-safe utility for converting 24-hour time strings and ranges to 12-hour AM/PM format (AC-001).
public enum ScheduleTimeFormatter: Sendable {

    /// Formats a 24-hour time string ("06:20", "13:00", "00:00") into a 12-hour string ("6:20 AM", "1:00 PM", "12:00 AM").
    ///
    /// - Parameter raw: The raw time string. If nil, empty, or unparseable, safe fallback is returned.
    /// - Returns: The formatted 12-hour string without leading zero on hours.
    public static func formatTo12Hour(_ raw: String?) -> String {
        guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return ""
        }

        // Return unchanged if already 12-hour formatted with AM/PM
        let upper = raw.uppercased()
        if upper.contains("AM") || upper.contains("PM") {
            return raw
        }

        let parts = raw.components(separatedBy: ":")
        guard parts.count >= 2,
              let hour = Int(parts[0].trimmingCharacters(in: .whitespaces)),
              let minute = Int(parts[1].prefix(2).trimmingCharacters(in: .whitespaces)),
              hour >= 0 && hour <= 23,
              minute >= 0 && minute <= 59 else {
            return raw
        }

        let period = hour < 12 ? "AM" : "PM"
        let displayHour = (hour % 12 == 0) ? 12 : (hour % 12)
        return String(format: "%d:%02d %@", displayHour, minute, period)
    }

    /// Formats a time range string ("06:20 – 10:00", "06:30 - 09:00", "12:00 — 18:30") into a standardized 12-hour range.
    ///
    /// Supports en-dash ('–'), em-dash ('—'), and hyphen ('-') separators. Normalizes range output with en-dash " – ".
    ///
    /// - Parameter raw: The raw time range string.
    /// - Returns: The 12-hour formatted time range or original string if unparseable.
    public static func formatTimeRangeTo12Hour(_ raw: String?) -> String {
        guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return ""
        }

        // Check common spaced separators first
        let spacedSeparators = [" – ", " — ", " - "]
        for sep in spacedSeparators {
            if raw.contains(sep) {
                let parts = raw.components(separatedBy: sep)
                if parts.count == 2 {
                    let start = parts[0].trimmingCharacters(in: .whitespaces)
                    let end = parts[1].trimmingCharacters(in: .whitespaces)
                    if start.contains(":") || end.contains(":") {
                        let formattedStart = formatTo12Hour(start)
                        let formattedEnd = formatTo12Hour(end)
                        return "\(formattedStart) – \(formattedEnd)"
                    }
                }
            }
        }

        // Check unspaced separators: en-dash, em-dash, hyphen
        let unspacedSeparators = ["–", "—", "-"]
        for sep in unspacedSeparators {
            if raw.contains(sep) {
                let parts = raw.components(separatedBy: sep)
                if parts.count == 2 {
                    let start = parts[0].trimmingCharacters(in: .whitespaces)
                    let end = parts[1].trimmingCharacters(in: .whitespaces)
                    if start.contains(":") && end.contains(":") {
                        let formattedStart = formatTo12Hour(start)
                        let formattedEnd = formatTo12Hour(end)
                        return "\(formattedStart) – \(formattedEnd)"
                    }
                }
            }
        }

        // Single time fallback or already formatted
        return formatTo12Hour(raw)
    }
}
