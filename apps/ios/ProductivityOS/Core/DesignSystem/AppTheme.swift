import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// User appearance preference backed by UserDefaults.
///
/// `.automatic` follows a fixed local-time schedule: light mode from 7:00 AM
/// until 7:00 PM, and Cozy Night from 7:00 PM until 7:00 AM.
public enum AppTheme: String, CaseIterable, Identifiable, Codable {
    case light = "Light"
    case cozyNight = "Cozy Night"
    case automatic = "Automatic"
    case system = "System"

    public var id: String { rawValue }

    /// Standard UserDefaults key for storing user theme selection.
    public static let storageKey = "app_theme_preference"

    /// Local hour when automatic mode switches to light (7 AM).
    public static let automaticDayStartHour = 7
    /// Local hour when automatic mode switches to Cozy Night (7 PM).
    public static let automaticNightStartHour = 19

    /// Maps the concrete theme option to SwiftUI's `ColorScheme?`.
    /// Returns `nil` for `.system` so the environment inherits from iOS system
    /// settings, and for `.automatic` because it must be resolved against a date.
    public var colorScheme: ColorScheme? {
        switch self {
        case .light:
            return .light
        case .cozyNight:
            // iOS draws Cozy Night as the light theme on dimmed paper; macOS keeps the dark one.
            #if canImport(UIKit)
            return .light
            #else
            return .dark
            #endif
        case .automatic, .system:
            return nil
        }
    }

    /// Resolves this preference to a concrete appearance at `date`.
    ///
    /// Explicit choices stay as selected; `.automatic` resolves to `.light`
    /// during [07:00, 19:00) and `.cozyNight` otherwise. `.system` stays
    /// `.system` so SwiftUI continues following the OS setting.
    public func resolvedTheme(
        at date: Date = Date(),
        calendar: Calendar = .current
    ) -> AppTheme {
        guard self == .automatic else { return self }
        let hour = calendar.component(.hour, from: date)
        let isDaytime = hour >= Self.automaticDayStartHour && hour < Self.automaticNightStartHour
        return isDaytime ? .light : .cozyNight
    }

    /// Color scheme for this preference at `date`.
    public func resolvedColorScheme(
        at date: Date = Date(),
        calendar: Calendar = .current
    ) -> ColorScheme? {
        resolvedTheme(at: date, calendar: calendar).colorScheme
    }

    /// Next instant when `.automatic` will change appearance, or `nil` for
    /// manual preferences. Useful for waking a timer exactly at 7 AM / 7 PM.
    public static func nextAutomaticTransition(
        after date: Date = Date(),
        calendar: Calendar = .current
    ) -> Date? {
        let startOfDay = calendar.startOfDay(for: date)
        guard let dayStart = calendar.date(byAdding: .hour, value: automaticDayStartHour, to: startOfDay),
              let nightStart = calendar.date(byAdding: .hour, value: automaticNightStartHour, to: startOfDay),
              let nextDayStart = calendar.date(byAdding: .day, value: 1, to: dayStart) else {
            return nil
        }
        if date < dayStart { return dayStart }
        if date < nightStart { return nightStart }
        return nextDayStart
    }

    #if canImport(UIKit)
    /// Maps the concrete theme option to UIKit's `UIUserInterfaceStyle` for window-level overrides.
    public var userInterfaceStyle: UIUserInterfaceStyle {
        switch self {
        case .light:
            return .light
        case .cozyNight:
            return .light
        case .automatic, .system:
            return .unspecified
        }
    }

    /// UIKit interface style for this preference at `date`.
    public func resolvedUserInterfaceStyle(
        at date: Date = Date(),
        calendar: Calendar = .current
    ) -> UIUserInterfaceStyle {
        resolvedTheme(at: date, calendar: calendar).userInterfaceStyle
    }
    #endif

    /// Applies this theme's `UIUserInterfaceStyle` to all connected UIKit windows so
    /// UIKit-backed controls, sheets, fullScreenCovers, and dynamic colors stay in sync.
    @MainActor
    public func applyToWindows(at date: Date = Date(), calendar: Calendar = .current) {
        #if canImport(UIKit)
        let style = resolvedUserInterfaceStyle(at: date, calendar: calendar)
        for scene in UIApplication.shared.connectedScenes {
            guard let windowScene = scene as? UIWindowScene else { continue }
            for window in windowScene.windows {
                window.overrideUserInterfaceStyle = style
                window.traitOverrides[EveningPaperTrait.self] = resolvedTheme(at: date, calendar: calendar) == .cozyNight
            }
        }
        #endif
    }

    /// SF Symbol icon associated with this theme option.
    public var iconName: String {
        switch self {
        case .light:
            return "sun.max.fill"
        case .cozyNight:
            return "moon.stars.fill"
        case .automatic:
            return "clock.arrow.circlepath"
        case .system:
            return "circle.righthalf.filled"
        }
    }
}
