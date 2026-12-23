import XCTest
import SwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif
@testable import ProductivityOS

final class AppThemeTests: XCTestCase {

    /// Cozy Night is dimmed paper on iOS and stays dark on macOS.
    private var cozyNightScheme: ColorScheme {
        #if canImport(UIKit)
        return .light
        #else
        return .dark
        #endif
    }

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone.current
        return calendar
    }

    private func date(hour: Int, minute: Int, day: Int = 21) -> Date {
        calendar.date(from: DateComponents(
            year: 2026,
            month: 12,
            day: day,
            hour: hour,
            minute: minute
        ))!
    }

    func testAppThemeCasesCountAndOrder() {
        let themes = AppTheme.allCases
        XCTAssertEqual(themes.count, 4, "Expected exactly 4 appearance themes")
        XCTAssertEqual(themes, [.light, .cozyNight, .automatic, .system])
    }

    func testRawValuesAndIdentifiable() {
        XCTAssertEqual(AppTheme.light.rawValue, "Light")
        XCTAssertEqual(AppTheme.cozyNight.rawValue, "Cozy Night")
        XCTAssertEqual(AppTheme.automatic.rawValue, "Automatic")
        XCTAssertEqual(AppTheme.system.rawValue, "System")

        for theme in AppTheme.allCases {
            XCTAssertEqual(theme.id, theme.rawValue)
            XCTAssertEqual(AppTheme(rawValue: theme.rawValue), theme)
        }

        XCTAssertNil(AppTheme(rawValue: "Dark"))
        XCTAssertNil(AppTheme(rawValue: "Unknown"))
    }

    func testColorSchemeMapping() {
        XCTAssertEqual(AppTheme.light.colorScheme, .light)
        XCTAssertEqual(AppTheme.cozyNight.colorScheme, cozyNightScheme)
        XCTAssertNil(AppTheme.automatic.colorScheme, "Automatic must be resolved against a date")
        XCTAssertNil(AppTheme.system.colorScheme, "System theme must return nil so SwiftUI follows the OS setting")
    }

    func testAutomaticThemeSwitchesAt7AMAnd7PM() {
        let cal = calendar
        XCTAssertEqual(AppTheme.automatic.resolvedTheme(at: date(hour: 6, minute: 59), calendar: cal), .cozyNight)
        XCTAssertEqual(AppTheme.automatic.resolvedTheme(at: date(hour: 7, minute: 0), calendar: cal), .light)
        XCTAssertEqual(AppTheme.automatic.resolvedTheme(at: date(hour: 12, minute: 0), calendar: cal), .light)
        XCTAssertEqual(AppTheme.automatic.resolvedTheme(at: date(hour: 18, minute: 59), calendar: cal), .light)
        XCTAssertEqual(AppTheme.automatic.resolvedTheme(at: date(hour: 19, minute: 0), calendar: cal), .cozyNight)
        XCTAssertEqual(AppTheme.automatic.resolvedTheme(at: date(hour: 23, minute: 59), calendar: cal), .cozyNight)
        XCTAssertEqual(AppTheme.automatic.resolvedTheme(at: date(hour: 0, minute: 0), calendar: cal), .cozyNight)

        XCTAssertEqual(AppTheme.automatic.resolvedColorScheme(at: date(hour: 8, minute: 0), calendar: cal), .light)
        XCTAssertEqual(AppTheme.automatic.resolvedColorScheme(at: date(hour: 20, minute: 0), calendar: cal), cozyNightScheme)

        // Explicit choices are never overridden by the clock.
        XCTAssertEqual(AppTheme.light.resolvedTheme(at: date(hour: 23, minute: 0), calendar: cal), .light)
        XCTAssertEqual(AppTheme.cozyNight.resolvedTheme(at: date(hour: 12, minute: 0), calendar: cal), .cozyNight)
        XCTAssertEqual(AppTheme.system.resolvedTheme(at: date(hour: 12, minute: 0), calendar: cal), .system)
    }

    func testNextAutomaticTransitionIs7AMOr7PM() {
        let cal = calendar
        XCTAssertEqual(
            AppTheme.nextAutomaticTransition(after: date(hour: 6, minute: 30), calendar: cal),
            date(hour: 7, minute: 0)
        )
        XCTAssertEqual(
            AppTheme.nextAutomaticTransition(after: date(hour: 7, minute: 0), calendar: cal),
            date(hour: 19, minute: 0)
        )
        XCTAssertEqual(
            AppTheme.nextAutomaticTransition(after: date(hour: 18, minute: 59), calendar: cal),
            date(hour: 19, minute: 0)
        )
        XCTAssertEqual(
            AppTheme.nextAutomaticTransition(after: date(hour: 19, minute: 0), calendar: cal),
            date(hour: 7, minute: 0, day: 22)
        )
    }

    #if canImport(UIKit)
    func testUserInterfaceStyleMapping() {
        XCTAssertEqual(AppTheme.light.userInterfaceStyle, .light)
        XCTAssertEqual(AppTheme.cozyNight.userInterfaceStyle, .light)
        XCTAssertEqual(AppTheme.automatic.userInterfaceStyle, .unspecified)
        XCTAssertEqual(
            AppTheme.automatic.resolvedUserInterfaceStyle(at: date(hour: 8, minute: 0), calendar: calendar),
            .light
        )
        XCTAssertEqual(
            AppTheme.automatic.resolvedUserInterfaceStyle(at: date(hour: 20, minute: 0), calendar: calendar),
            .light
        )
        XCTAssertEqual(AppTheme.system.userInterfaceStyle, .unspecified)
    }
    #endif

    func testIconNames() {
        XCTAssertEqual(AppTheme.light.iconName, "sun.max.fill")
        XCTAssertEqual(AppTheme.cozyNight.iconName, "moon.stars.fill")
        XCTAssertEqual(AppTheme.automatic.iconName, "clock.arrow.circlepath")
        XCTAssertEqual(AppTheme.system.iconName, "circle.righthalf.filled")

        for theme in AppTheme.allCases {
            XCTAssertFalse(theme.iconName.isEmpty)
        }
    }

    func testStorageKey() {
        XCTAssertEqual(AppTheme.storageKey, "app_theme_preference")
    }

    func testCodableSerialization() throws {
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()

        for theme in AppTheme.allCases {
            let data = try encoder.encode(theme)
            let jsonString = String(data: data, encoding: .utf8)
            XCTAssertEqual(jsonString, "\"\(theme.rawValue)\"")

            let decoded = try decoder.decode(AppTheme.self, from: data)
            XCTAssertEqual(decoded, theme)
        }
    }

    func testClaudeCodeColorTokens() {
        XCTAssertEqual(AppColors.nightCanvas, Color(hex: "1C1B19"))
        XCTAssertEqual(AppColors.nightSurface, Color(hex: "262523"))
        XCTAssertEqual(AppColors.nightSurfaceElevated, Color(hex: "32302D"))
        XCTAssertEqual(AppColors.nightBorder, Color(hex: "3A3835"))
        XCTAssertEqual(AppColors.nightTextPrimary, Color(hex: "E6E3DA"))
        XCTAssertEqual(AppColors.nightTextSecondary, Color(hex: "B4B0A5"))
        XCTAssertEqual(AppColors.nightTextTertiary, Color(hex: "928E83"))
        XCTAssertEqual(AppColors.nightAccent, Color(hex: "DD8A68"))
        XCTAssertEqual(AppColors.nightAccentDark, Color(hex: "A84F30"))
        XCTAssertEqual(AppColors.nightGold, Color(hex: "E8C47C"))
        XCTAssertEqual(AppColors.nightSage, Color(hex: "7EC699"))

        XCTAssertEqual(AppColors.nightPriorityHighBg, Color(hex: "38291F"))
        XCTAssertEqual(AppColors.nightPriorityHighText, Color(hex: "DD8A68"))
        XCTAssertEqual(AppColors.nightPriorityMediumBg, Color(hex: "3B321D"))
        XCTAssertEqual(AppColors.nightPriorityMediumText, Color(hex: "E8C47C"))
        XCTAssertEqual(AppColors.nightPriorityLowBg, Color(hex: "223326"))
        XCTAssertEqual(AppColors.nightPriorityLowText, Color(hex: "7EC699"))

        XCTAssertEqual(AppColors.cozyCanvasDark, Color(hex: "1C1B19"))
        XCTAssertEqual(AppColors.cozyAccent, Color(hex: "C15F3C"))
        XCTAssertEqual(AppColors.flapCardDark, Color(hex: "262523"))
        XCTAssertEqual(AppColors.flapTextLight, Color(hex: "E6E3DA"))

        _ = AppColors.nightAccentGradient
    }

    // MARK: - ios-soft-dark-theme

    private func darkContrast(_ foreground: Color, on background: Color) -> Double {
        func luminance(_ color: Color) -> Double {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            #if canImport(UIKit)
            UIColor(color)
                .resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))
                .getRed(&r, green: &g, blue: &b, alpha: &a)
            #elseif canImport(AppKit)
            NSAppearance(named: .darkAqua)?.performAsCurrentDrawingAppearance {
                NSColor(color).usingColorSpace(.sRGB)?.getRed(&r, green: &g, blue: &b, alpha: &a)
            }
            #endif
            let linear = [r, g, b].map { c -> Double in
                let v = Double(c)
                return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]
        }
        let values = [luminance(foreground), luminance(background)].sorted()
        return (values[1] + 0.05) / (values[0] + 0.05)
    }

    func testSoftDarkPrimaryTextIsReadableWithoutGlare() {
        for background in [AppColors.canvas, AppColors.surface] {
            let ratio = darkContrast(AppColors.textPrimary, on: background)
            XCTAssertGreaterThanOrEqual(ratio, 7, "AC-001")
            XCTAssertLessThanOrEqual(ratio, 14, "AC-001")
        }
    }

    func testSoftDarkSupportingTextContrast() {
        var pairs: [(String, Color, Color)] = [
            ("secondary", AppColors.textSecondary, AppColors.surface),
            ("tertiary", AppColors.textTertiary, AppColors.surface),
            ("accent", AppColors.primary, AppColors.surface),
            ("high priority", AppColors.priorityHighText, AppColors.priorityHighBackground),
        ]
        for phaseId in SchedulePhaseId.allCases {
            let theme = phaseId.shiftTheme
            pairs.append(("\(phaseId) label", theme.accent, theme.background))
        }
        for (name, foreground, background) in pairs {
            XCTAssertGreaterThanOrEqual(darkContrast(foreground, on: background), 4.5, "AC-002 \(name)")
        }
    }

    func testSoftDarkAccentFillCarriesWhiteContent() {
        XCTAssertGreaterThanOrEqual(darkContrast(.white, on: AppColors.primaryFill), 4.5, "AC-003")
    }

    #if canImport(UIKit)
    private func evening(_ color: Color) -> UIColor {
        UIColor(color).resolvedColor(with: UITraitCollection { $0[EveningPaperTrait.self] = true })
    }

    private func contrast(_ foreground: UIColor, _ background: UIColor) -> Double {
        func luminance(_ color: UIColor) -> Double {
            var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
            color.getRed(&r, green: &g, blue: &b, alpha: &a)
            let linear = [r, g, b].map { c -> Double in
                let v = Double(c)
                return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]
        }
        let values = [luminance(foreground), luminance(background)].sorted()
        return (values[1] + 0.05) / (values[0] + 0.05)
    }

    func testEveningPaperDimsWhiteToCream() {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        evening(AppColors.surface).getRed(&r, green: &g, blue: &b, alpha: &a)
        XCTAssertLessThan(r, 0.96, "AC-005")
        XCTAssertGreaterThan(r, g, "AC-005 warm")
        XCTAssertGreaterThan(g, b, "AC-005 warm")
    }

    func testEveningPaperTextContrast() {
        var pairs: [(String, Color, Color)] = [
            ("primary text", AppColors.textPrimary, AppColors.surface),
            ("secondary", AppColors.textSecondary, AppColors.surface),
            ("tertiary", AppColors.textTertiary, AppColors.surface),
            ("accent", AppColors.primary, AppColors.surface),
        ]
        for phaseId in SchedulePhaseId.allCases {
            let theme = phaseId.shiftTheme
            pairs.append(("\(phaseId) label", theme.accent, theme.background))
        }
        for (name, foreground, background) in pairs {
            XCTAssertGreaterThanOrEqual(contrast(evening(foreground), evening(background)), 4.5, "AC-006 \(name)")
        }
    }
    #endif

    func testClaudeApproachableCozyColorTokens() {
        XCTAssertEqual(AppColors.cozyCanvasLight, Color(hex: "F4F3EE"))
        XCTAssertEqual(AppColors.cozySurfaceLight, Color(hex: "FFFFFF"))
        XCTAssertEqual(AppColors.cozySurfaceSecondary, Color(hex: "EBE9E1"))
        XCTAssertEqual(AppColors.cozyBorderLight, Color(hex: "B1ADA1").opacity(0.35))
        XCTAssertEqual(AppColors.cozyAccent, Color(hex: "C15F3C"))
        XCTAssertEqual(AppColors.cozyAccentDark, Color(hex: "A84F30"))
        XCTAssertEqual(AppColors.cozyAccentDeep, Color(hex: "BF5B3B"))
        XCTAssertEqual(AppColors.cozyAccentTint, Color(hex: "F8ECE7"))
        XCTAssertEqual(AppColors.cozyTextPrimary, Color(hex: "141413"))
        XCTAssertEqual(AppColors.cozyTextSecondary, Color(hex: "6E6A62"))
        XCTAssertEqual(AppColors.cozyTextTertiary, Color(hex: "B1ADA1"))

        XCTAssertEqual(AppColors.flapCardLight, Color.white)
        XCTAssertEqual(AppColors.flapCardBorder, Color(hex: "B1ADA1").opacity(0.35))
        XCTAssertEqual(AppColors.flapTextDark, Color(hex: "141413"))
    }

    func testDynamicColorResolution() {
        let lightColor = Color(hex: "F4F3EE")
        let darkColor = Color(hex: "141413")
        let dynamicColor = Color.dynamic(light: lightColor, dark: darkColor)

        #if canImport(UIKit)
        let lightTraits = UITraitCollection(userInterfaceStyle: .light)
        let darkTraits = UITraitCollection(userInterfaceStyle: .dark)
        let uiColor = UIColor(dynamicColor)
        let resolvedLight = uiColor.resolvedColor(with: lightTraits)
        let resolvedDark = uiColor.resolvedColor(with: darkTraits)
        XCTAssertNotEqual(resolvedLight, resolvedDark)
        #elseif canImport(AppKit)
        let nsColor = NSColor(dynamicColor)
        if let lightAppearance = NSAppearance(named: .aqua),
           let darkAppearance = NSAppearance(named: .darkAqua) {
            var resolvedLight: NSColor?
            var resolvedDark: NSColor?
            lightAppearance.performAsCurrentDrawingAppearance {
                resolvedLight = nsColor.usingColorSpace(.sRGB)
            }
            darkAppearance.performAsCurrentDrawingAppearance {
                resolvedDark = nsColor.usingColorSpace(.sRGB)
            }
            XCTAssertNotNil(resolvedLight)
            XCTAssertNotNil(resolvedDark)
            XCTAssertNotEqual(resolvedLight, resolvedDark)
        }
        #endif
    }

    func testAppColorsDynamicResolution() {
        let adaptiveTokens: [(String, Color)] = [
            ("canvas", AppColors.canvas),
            ("canvasSecondary", AppColors.canvasSecondary),
            ("surface", AppColors.surface),
            ("surfaceBorder", AppColors.surfaceBorder),
            ("textPrimary", AppColors.textPrimary),
            ("textSecondary", AppColors.textSecondary),
            ("textTertiary", AppColors.textTertiary),
            ("primaryTint", AppColors.primaryTint),
            ("priorityHighBackground", AppColors.priorityHighBackground),
            ("priorityMediumBackground", AppColors.priorityMediumBackground),
            ("priorityMediumText", AppColors.priorityMediumText),
            ("priorityLowBackground", AppColors.priorityLowBackground),
            ("priorityLowText", AppColors.priorityLowText),
        ]

        #if canImport(UIKit)
        let lightTraits = UITraitCollection(userInterfaceStyle: .light)
        let darkTraits = UITraitCollection(userInterfaceStyle: .dark)
        for (name, color) in adaptiveTokens {
            let uiColor = UIColor(color)
            let light = uiColor.resolvedColor(with: lightTraits)
            let dark = uiColor.resolvedColor(with: darkTraits)
            XCTAssertNotEqual(light, dark, "Expected \(name) to resolve differently in light vs dark mode")
        }
        #elseif canImport(AppKit)
        guard let lightAppearance = NSAppearance(named: .aqua),
              let darkAppearance = NSAppearance(named: .darkAqua) else {
            XCTFail("Missing system appearances")
            return
        }
        for (name, color) in adaptiveTokens {
            let nsColor = NSColor(color)
            var light: NSColor?
            var dark: NSColor?
            lightAppearance.performAsCurrentDrawingAppearance {
                light = nsColor.usingColorSpace(.sRGB)
            }
            darkAppearance.performAsCurrentDrawingAppearance {
                dark = nsColor.usingColorSpace(.sRGB)
            }
            XCTAssertNotNil(light, "Expected light resolution for \(name)")
            XCTAssertNotNil(dark, "Expected dark resolution for \(name)")
            XCTAssertNotEqual(light, dark, "Expected \(name) to resolve differently in light vs dark mode")
        }
        #endif
    }

    func testFoundationTokensExactDynamicResolution() {
        let expectedTokens: [(String, Color, Color, Color)] = [
            ("canvas", AppColors.canvas, Color(hex: "F4F3EE"), AppColors.nightCanvas),
            ("canvasSecondary", AppColors.canvasSecondary, Color(hex: "EBE9E1"), AppColors.nightSurfaceElevated),
            ("surface", AppColors.surface, Color(hex: "FFFFFF"), AppColors.nightSurface),
            ("surfaceBorder", AppColors.surfaceBorder, Color(hex: "B1ADA1").opacity(0.35), AppColors.nightBorder),
            ("textPrimary", AppColors.textPrimary, Color(hex: "141413"), AppColors.nightTextPrimary),
            ("textSecondary", AppColors.textSecondary, Color(hex: "6E6A62"), AppColors.nightTextSecondary),
            ("textTertiary", AppColors.textTertiary, Color(hex: "B1ADA1"), AppColors.nightTextTertiary),
            ("primary", AppColors.primary, Color(hex: "C15F3C"), AppColors.nightAccent),
            ("primaryDark", AppColors.primaryDark, Color(hex: "A84F30"), AppColors.nightAccentDark),
            ("priorityHighBackground", AppColors.priorityHighBackground, Color(hex: "F8ECE7"), AppColors.nightPriorityHighBg),
            ("priorityHighText", AppColors.priorityHighText, Color(hex: "C15F3C"), AppColors.nightPriorityHighText),
            ("priorityMediumBackground", AppColors.priorityMediumBackground, Color(hex: "FEF3C7"), AppColors.nightPriorityMediumBg),
            ("priorityMediumText", AppColors.priorityMediumText, Color(hex: "D9822B"), AppColors.nightPriorityMediumText),
            ("priorityLowBackground", AppColors.priorityLowBackground, Color(hex: "E8EFE5"), AppColors.nightPriorityLowBg),
            ("priorityLowText", AppColors.priorityLowText, Color(hex: "608558"), AppColors.nightPriorityLowText),
        ]

        #if canImport(UIKit)
        let lightTraits = UITraitCollection(userInterfaceStyle: .light)
        let darkTraits = UITraitCollection(userInterfaceStyle: .dark)
        for (name, dynamicColor, expectedLight, expectedDark) in expectedTokens {
            let uiColor = UIColor(dynamicColor)
            let resolvedLight = uiColor.resolvedColor(with: lightTraits)
            let resolvedDark = uiColor.resolvedColor(with: darkTraits)
            let expectedLightUI = UIColor(expectedLight).resolvedColor(with: lightTraits)
            let expectedDarkUI = UIColor(expectedDark).resolvedColor(with: darkTraits)

            var r1: CGFloat = 0, g1: CGFloat = 0, b1: CGFloat = 0, a1: CGFloat = 0
            var r2: CGFloat = 0, g2: CGFloat = 0, b2: CGFloat = 0, a2: CGFloat = 0
            resolvedLight.getRed(&r1, green: &g1, blue: &b1, alpha: &a1)
            expectedLightUI.getRed(&r2, green: &g2, blue: &b2, alpha: &a2)
            XCTAssertEqual(r1, r2, accuracy: 0.015, "Mismatch light red for \(name)")
            XCTAssertEqual(g1, g2, accuracy: 0.015, "Mismatch light green for \(name)")
            XCTAssertEqual(b1, b2, accuracy: 0.015, "Mismatch light blue for \(name)")

            var r3: CGFloat = 0, g3: CGFloat = 0, b3: CGFloat = 0, a3: CGFloat = 0
            var r4: CGFloat = 0, g4: CGFloat = 0, b4: CGFloat = 0, a4: CGFloat = 0
            resolvedDark.getRed(&r3, green: &g3, blue: &b3, alpha: &a3)
            expectedDarkUI.getRed(&r4, green: &g4, blue: &b4, alpha: &a4)
            XCTAssertEqual(r3, r4, accuracy: 0.015, "Mismatch dark red for \(name)")
            XCTAssertEqual(g3, g4, accuracy: 0.015, "Mismatch dark green for \(name)")
            XCTAssertEqual(b3, b4, accuracy: 0.015, "Mismatch dark blue for \(name)")
        }
        #elseif canImport(AppKit)
        guard let lightAppearance = NSAppearance(named: .aqua),
              let darkAppearance = NSAppearance(named: .darkAqua) else {
            XCTFail("Missing system appearances")
            return
        }
        for (name, dynamicColor, expectedLight, expectedDark) in expectedTokens {
            let nsColor = NSColor(dynamicColor)
            let expectedLightNS = NSColor(expectedLight).usingColorSpace(.sRGB)
            let expectedDarkNS = NSColor(expectedDark).usingColorSpace(.sRGB)

            var resolvedLight: NSColor?
            var resolvedDark: NSColor?
            lightAppearance.performAsCurrentDrawingAppearance {
                resolvedLight = nsColor.usingColorSpace(.sRGB)
            }
            darkAppearance.performAsCurrentDrawingAppearance {
                resolvedDark = nsColor.usingColorSpace(.sRGB)
            }

            XCTAssertNotNil(resolvedLight, "Expected light resolution for \(name)")
            XCTAssertNotNil(resolvedDark, "Expected dark resolution for \(name)")

            if let l = resolvedLight, let el = expectedLightNS {
                XCTAssertEqual(l.redComponent, el.redComponent, accuracy: 0.015, "Mismatch light red for \(name)")
                XCTAssertEqual(l.greenComponent, el.greenComponent, accuracy: 0.015, "Mismatch light green for \(name)")
                XCTAssertEqual(l.blueComponent, el.blueComponent, accuracy: 0.015, "Mismatch light blue for \(name)")
            }

            if let d = resolvedDark, let ed = expectedDarkNS {
                XCTAssertEqual(d.redComponent, ed.redComponent, accuracy: 0.015, "Mismatch dark red for \(name)")
                XCTAssertEqual(d.greenComponent, ed.greenComponent, accuracy: 0.015, "Mismatch dark green for \(name)")
                XCTAssertEqual(d.blueComponent, ed.blueComponent, accuracy: 0.015, "Mismatch dark blue for \(name)")
            }
        }
        #endif
    }

    func testScheduleShiftThemeDynamicResolution() {
        for phaseId in SchedulePhaseId.allCases {
            let theme = ScheduleShiftTheme.theme(for: phaseId)
            #if canImport(UIKit)
            let lightTraits = UITraitCollection(userInterfaceStyle: .light)
            let darkTraits = UITraitCollection(userInterfaceStyle: .dark)
            let bgUI = UIColor(theme.background)
            let borderUI = UIColor(theme.border)
            XCTAssertNotEqual(bgUI.resolvedColor(with: lightTraits), bgUI.resolvedColor(with: darkTraits))
            XCTAssertNotEqual(borderUI.resolvedColor(with: lightTraits), borderUI.resolvedColor(with: darkTraits))
            #elseif canImport(AppKit)
            if let lightAppearance = NSAppearance(named: .aqua),
               let darkAppearance = NSAppearance(named: .darkAqua) {
                let bgNS = NSColor(theme.background)
                let borderNS = NSColor(theme.border)
                var lightBg: NSColor?
                var darkBg: NSColor?
                var lightBorder: NSColor?
                var darkBorder: NSColor?
                lightAppearance.performAsCurrentDrawingAppearance {
                    lightBg = bgNS.usingColorSpace(.sRGB)
                    lightBorder = borderNS.usingColorSpace(.sRGB)
                }
                darkAppearance.performAsCurrentDrawingAppearance {
                    darkBg = bgNS.usingColorSpace(.sRGB)
                    darkBorder = borderNS.usingColorSpace(.sRGB)
                }
                XCTAssertNotEqual(lightBg, darkBg, "Expected \(phaseId) background to adapt dynamically")
                XCTAssertNotEqual(lightBorder, darkBorder, "Expected \(phaseId) border to adapt dynamically")
            }
            #endif
        }
    }
}
