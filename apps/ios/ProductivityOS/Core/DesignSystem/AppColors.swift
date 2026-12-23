import SwiftUI

/// Approved design system colors matching `today.png` and `focsu-flow.png`
public enum AppColors {
    // MARK: - Light Mode Canvas & Surfaces
    /// Claude Warm Linen / Parchment Oatmeal base background in light mode, Claude base charcoal canvas in dark mode
    public static let canvas = Color.dynamic(light: Color(hex: "F4F3EE"), dark: nightCanvas)
    /// Warm Stone / Taupe secondary surface for cards, inputs, and chips
    public static let canvasSecondary = Color.dynamic(light: Color(hex: "EBE9E1"), dark: nightSurfaceElevated)
    /// Light Warm Ivory Cream surface in light mode, Claude dark stone card surface in dark mode
    public static let surface = Color.dynamic(light: Color.white, dark: nightSurface)
    /// Behind `Form` sections. Light value matches the iOS grouped background.
    public static let formCanvas = Color.dynamic(light: Color(hex: "F2F2F7"), dark: nightCanvas)
    /// Subtle warm stone card border stroke rim
    public static let surfaceBorder = Color.dynamic(light: Color(hex: "B1ADA1").opacity(0.35), dark: nightBorder)
    /// Clean high-contrast card surface for focal content
    public static let cozySurfaceHighContrast = Color.dynamic(light: Color.white, dark: nightSurfaceElevated)
    
    // MARK: - Brand & Accents
    /// Primary vibrant terracotta accent in light mode, Claude Burnt Orange in dark mode
    public static let primary = Color.dynamic(light: Color(hex: "C15F3C"), dark: nightAccent, evening: Color(hex: "9C4526"))
    /// Deeper terracotta for pressed/active states
    public static let primaryDark = Color.dynamic(light: Color(hex: "A84F30"), dark: nightAccentDark)
    /// Soft terracotta wash for badges, subtle backgrounds, and pill indicators
    public static let primaryTint = Color.dynamic(light: Color(hex: "F8ECE7"), dark: nightAccent.opacity(0.15))
    /// Solid accent for surfaces that carry white content; `primary` is for text and icons.
    public static let primaryFill = Color.dynamic(light: Color(hex: "C15F3C"), dark: nightAccentFill)
    /// Vibrant terracotta gradient for hero buttons
    public static let primaryGradient = LinearGradient(
        colors: [
            primaryFill,
            Color.dynamic(light: Color(hex: "A84F30"), dark: nightAccentDark)
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // MARK: - Text & Content
    /// Warm Near-Black Charcoal primary high-contrast text color
    public static let textPrimary = Color.dynamic(light: Color(hex: "141413"), dark: nightTextPrimary)
    /// Muted Graphite secondary medium-contrast text color
    public static let textSecondary = Color.dynamic(light: Color(hex: "6E6A62"), dark: nightTextSecondary, evening: Color(hex: "545046"))
    /// Subdued Sand Gray tertiary / placeholder text color
    public static let textTertiary = Color.dynamic(light: Color(hex: "B1ADA1"), dark: nightTextTertiary, evening: Color(hex: "6E695E"))
    
    // MARK: - Priority Pills (Approved Design Reference)
    /// High priority badge background (warm terracotta wash in light, Claude deep red in dark)
    public static let priorityHighBackground = Color.dynamic(light: Color(hex: "F8ECE7"), dark: nightPriorityHighBg)
    /// High priority badge foreground text (Claude Vibrant Terracotta)
    public static let priorityHighText = Color.dynamic(light: Color(hex: "C15F3C"), dark: nightPriorityHighText)
    
    /// Medium priority badge background (soft warm cream amber wash in light, Claude warm amber in dark)
    public static let priorityMediumBackground = Color.dynamic(light: Color(hex: "FEF3C7"), dark: nightPriorityMediumBg)
    /// Medium priority badge foreground text (warm amber)
    public static let priorityMediumText = Color.dynamic(light: Color(hex: "D9822B"), dark: nightPriorityMediumText)
    
    /// Low priority badge background (soft sage wash in light, Claude deep green in dark)
    public static let priorityLowBackground = Color.dynamic(light: Color(hex: "E8EFE5"), dark: nightPriorityLowBg)
    /// Low priority badge foreground text (Claude approachable sage olive green)
    public static let priorityLowText = Color.dynamic(light: Color(hex: "608558"), dark: nightPriorityLowText)

    /// Success state (network 2xx, completed actions).
    public static let success = Color.dynamic(light: Color(hex: "1E9E6A"), dark: nightSage)
    public static let successTint = Color.dynamic(light: Color(hex: "E6F6EE"), dark: nightSage.opacity(0.18))

    /// Warning / Overflow state (bedtime shifts, amber indicators).
    public static let warning = Color.dynamic(light: Color(hex: "D9822B"), dark: nightGold)
    public static let warningTint = Color.dynamic(light: Color(hex: "FEF3C7"), dark: nightGold.opacity(0.18))

    // MARK: - Focus Mode Environment (Deep Navy & Glowing Accents)
    /// Deep dark navy background for active focus
    public static let focusCanvas = Color(hex: "08071A")
    /// Secondary dark background for focus controls and cards
    public static let focusSurface = Color(hex: "12102B")
    /// Focus card border
    public static let focusSurfaceBorder = Color(hex: "231F4F")
    /// Focus control button circular background
    public static let focusControlBackground = Color(hex: "1A173B")
    /// Focus control button active primary
    public static let focusControlPrimary = Color(hex: "6C47FF")
    
    /// Glowing Focus ring gradient
    public static let focusRingGradient = AngularGradient(
        gradient: Gradient(colors: [
            Color(hex: "6C47FF"),
            Color(hex: "9B7BF7"),
            Color(hex: "C4B5FD"),
            Color(hex: "7C5CFC"),
            Color(hex: "6C47FF")
        ]),
        center: .center
    )
    
    /// Unfilled focus ring track color
    public static let focusRingTrack = Color(hex: "1C193F")

    // MARK: - Cozy Mooas Flip Clock & Desk Theme
    /// Warm linen/oat canvas for light cozy mode
    public static let cozyCanvasLight = Color(hex: "F4F3EE")
    /// Deep espresso/charcoal background for dark focus
    public static let cozyCanvasDark = Color(hex: "1C1B19")

    /// Solid beech / natural warm oak pedestal top
    public static let woodPedestalLight = Color(hex: "D7A878")
    /// Warm oak front bevel / shaded edge
    public static let woodPedestalBevel = Color(hex: "C49563")
    /// Dark walnut wood pedestal
    public static let woodPedestalDark = Color(hex: "423327")

    /// Warm matte ivory/cream flap card
    public static let flapCardLight = Color.white
    /// Dark charcoal flap card
    public static let flapCardDark = Color(hex: "262523")
    /// Subtle flap card border stroke
    public static let flapCardBorder = Color(hex: "B1ADA1").opacity(0.35)
    /// Equator seam divider color
    public static let flapCardSeam = Color(hex: "1A1816").opacity(0.18)

    /// High-contrast mechanical graphite digits
    public static let flapTextDark = Color(hex: "141413")
    /// Candlelight cream digits for dark cards
    public static let flapTextLight = Color(hex: "E6E3DA")

    /// Warm vibrant terracotta accent
    public static let cozyAccent = Color(hex: "C15F3C")
    /// Soft terracotta tint for badges and pressed states
    public static let cozyAccentTint = Color(hex: "F8ECE7")

    /// Additional Claude Approachable Cozy design tokens (Figma node 1:518)
    public static let cozySurfaceLight = Color(hex: "FFFFFF")
    public static let cozySurfaceSecondary = Color(hex: "EBE9E1")
    public static let cozyBorderLight = Color(hex: "B1ADA1").opacity(0.35)
    public static let cozyAccentDark = Color(hex: "A84F30")
    public static let cozyAccentDeep = Color(hex: "BF5B3B")
    public static let cozyTextPrimary = Color(hex: "141413")
    public static let cozyTextSecondary = Color(hex: "6E6A62")
    public static let cozyTextTertiary = Color(hex: "B1ADA1")

    // MARK: - Claude Code Theme (Dark Appearance)
    /// Claude base charcoal canvas background
    public static let nightCanvas = Color(hex: "1C1B19")
    /// Claude dark stone card surface
    public static let nightSurface = Color(hex: "262523")
    /// Claude elevated chip surface for pills and secondary controls
    public static let nightSurfaceElevated = Color(hex: "32302D")
    /// Claude subtle stone border rim
    public static let nightBorder = Color(hex: "3A3835")
    /// Anthropic Cream primary typography for titles and digits
    public static let nightTextPrimary = Color(hex: "E6E3DA")
    /// Claude muted stone text for secondary captions and subtitles
    public static let nightTextSecondary = Color(hex: "B4B0A5")
    /// Claude subdued stone text for tertiary / placeholder text
    public static let nightTextTertiary = Color(hex: "928E83")
    /// Claude signature Burnt Orange / Terracotta accent for active pills and buttons
    public static let nightAccent = Color(hex: "DD8A68")
    /// Deeper terracotta for solid fills behind white content
    public static let nightAccentFill = Color(hex: "B5593A")
    /// Deep burnt orange for gradient endpoints and pressed states
    public static let nightAccentDark = Color(hex: "A84F30")
    /// Claude warm amber for highlights and paused states
    public static let nightGold = Color(hex: "E8C47C")
    /// Claude soft muted green for active session pills
    public static let nightSage = Color(hex: "7EC699")

    // MARK: - Dark Shift Tokens (ios-soft-dark-theme)
    public static let nightMorningAccent = Color(hex: "E8955F")
    public static let nightMorningBg = Color(hex: "322820")
    public static let nightMorningBorder = Color(hex: "4A3628")
    public static let nightAfternoonAccent = Color(hex: "73B4D6")
    public static let nightAfternoonBg = Color(hex: "212C33")
    public static let nightAfternoonBorder = Color(hex: "314854")
    public static let nightBedtimeAccent = Color(hex: "A3A6E8")
    public static let nightBedtimeBg = Color(hex: "292836")
    public static let nightBedtimeBorder = Color(hex: "424160")
    public static let nightFocusAccent = Color(hex: "C09BE0")
    public static let nightFocusBg = Color(hex: "2E2735")
    public static let nightFocusBorder = Color(hex: "4A3B59")
    /// Completed habit card background
    public static let nightCompletedBg = Color(hex: "253128")

    // MARK: - Claude Code Priority Tokens
    /// High priority badge background in Claude Code
    public static let nightPriorityHighBg = Color(hex: "38291F")
    /// High priority badge text in Claude Code
    public static let nightPriorityHighText = Color(hex: "DD8A68")

    /// Medium priority badge background in Claude Code
    public static let nightPriorityMediumBg = Color(hex: "3B321D")
    /// Medium priority badge text in Claude Code
    public static let nightPriorityMediumText = Color(hex: "E8C47C")

    /// Low priority badge background in Claude Code
    public static let nightPriorityLowBg = Color(hex: "223326")
    /// Low priority badge text in Claude Code
    public static let nightPriorityLowText = Color(hex: "7EC699")

    /// Claude Burnt Orange gradient for hero buttons
    public static let nightAccentGradient = LinearGradient(
        colors: [nightAccentFill, nightAccentDark],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

extension View {
    /// Paints a `Form` with app colours, so evening paper can dim it; the system
    /// backgrounds stay white. Pair with `.listRowBackground(AppColors.surface)`.
    func appFormBackground() -> some View {
        #if os(iOS)
        scrollContentBackground(.hidden)
            .background(AppColors.formCanvas.ignoresSafeArea())
        #else
        self
        #endif
    }
}
