import SwiftUI

/// Circadian theme colors and iconography for schedule shifts.
public struct ScheduleShiftTheme: Sendable, Equatable {
    public let icon: String
    public let accentHex: String
    public let backgroundHex: String
    public let borderHex: String
    public let darkBackgroundHex: String?
    public let darkBorderHex: String?
    public let darkAccentHex: String?
    public let eveningAccentHex: String?

    /// Accent for text, icons and lines.
    public var accent: Color {
        guard let darkAccentHex else { return fill }
        return Color.dynamic(
            light: fill,
            dark: Color(hex: darkAccentHex),
            evening: eveningAccentHex.map { Color(hex: $0) }
        )
    }
    /// Accent for solid surfaces carrying white content, the same in both appearances.
    public var fill: Color { Color(hex: accentHex) }
    public var background: Color {
        if let darkBackgroundHex {
            return Color.dynamic(light: Color(hex: backgroundHex), dark: Color(hex: darkBackgroundHex))
        }
        return Color.dynamic(light: Color(hex: backgroundHex), dark: AppColors.nightSurface)
    }
    public var border: Color {
        if let darkBorderHex {
            return Color.dynamic(light: Color(hex: borderHex), dark: Color(hex: darkBorderHex))
        }
        return Color.dynamic(light: Color(hex: borderHex), dark: AppColors.nightBorder)
    }

    public init(
        icon: String,
        accentHex: String,
        backgroundHex: String,
        borderHex: String,
        darkBackgroundHex: String? = nil,
        darkBorderHex: String? = nil,
        darkAccentHex: String? = nil,
        eveningAccentHex: String? = nil
    ) {
        self.icon = icon
        self.accentHex = accentHex
        self.backgroundHex = backgroundHex
        self.borderHex = borderHex
        self.darkBackgroundHex = darkBackgroundHex
        self.darkBorderHex = darkBorderHex
        self.darkAccentHex = darkAccentHex
        self.eveningAccentHex = eveningAccentHex
    }

    public static func theme(for phaseId: SchedulePhaseId) -> ScheduleShiftTheme {
        switch phaseId {
        case .morning:
            return ScheduleShiftTheme(
                icon: "sun.max.fill",
                accentHex: "EA580C",
                backgroundHex: "FFF7ED",
                borderHex: "FDBA74",
                darkBackgroundHex: "322820",
                darkBorderHex: "4A3628",
                darkAccentHex: "E8955F",
                eveningAccentHex: "9A3F0A"
            )
        case .afternoon:
            return ScheduleShiftTheme(
                icon: "bolt.fill",
                accentHex: "0284C7",
                backgroundHex: "F0F9FF",
                borderHex: "7DD3FC",
                darkBackgroundHex: "212C33",
                darkBorderHex: "314854",
                darkAccentHex: "73B4D6",
                eveningAccentHex: "05587F"
            )
        case .bedtime:
            return ScheduleShiftTheme(
                icon: "moon.stars.fill",
                accentHex: "4338CA",
                backgroundHex: "EEF2FF",
                borderHex: "A5B4FC",
                darkBackgroundHex: "292836",
                darkBorderHex: "424160",
                darkAccentHex: "A3A6E8",
                eveningAccentHex: "3A30A8"
            )
        case .deepFocus:
            return ScheduleShiftTheme(
                icon: "brain.head.profile",
                accentHex: "9333EA",
                backgroundHex: "FAF5FF",
                borderHex: "E9D5FF",
                darkBackgroundHex: "2E2735",
                darkBorderHex: "4A3B59",
                darkAccentHex: "C09BE0",
                eveningAccentHex: "6D25AD"
            )
        }
    }
}

extension SchedulePhaseId {
    public var shiftTheme: ScheduleShiftTheme {
        ScheduleShiftTheme.theme(for: self)
    }
}

/// Prominent, beautifully styled shift header section anchor for each phase in the daily schedule.
public struct ScheduleShiftHeaderView: View {
    public let phaseId: SchedulePhaseId
    public let title: String
    public let subtitle: String
    public let timeRange: String
    public let shiftNumber: Int?
    public let completedCount: Int
    public let totalCount: Int
    public var onAddStep: () -> Void

    public init(
        phaseId: SchedulePhaseId,
        title: String,
        subtitle: String,
        timeRange: String,
        shiftNumber: Int? = nil,
        completedCount: Int = 0,
        totalCount: Int = 0,
        onAddStep: @escaping () -> Void
    ) {
        self.phaseId = phaseId
        self.title = title
        self.subtitle = subtitle
        self.timeRange = timeRange
        self.shiftNumber = shiftNumber
        self.completedCount = completedCount
        self.totalCount = totalCount
        self.onAddStep = onAddStep
    }

    public init(
        phase: SchedulePhase,
        shiftNumber: Int? = nil,
        completedCount: Int = 0,
        totalCount: Int = 0,
        onAddStep: @escaping () -> Void
    ) {
        self.init(
            phaseId: phase.id,
            title: phase.title,
            subtitle: phase.subtitle,
            timeRange: phase.timeRange,
            shiftNumber: shiftNumber,
            completedCount: completedCount,
            totalCount: totalCount,
            onAddStep: onAddStep
        )
    }

    private var theme: ScheduleShiftTheme {
        phaseId.shiftTheme
    }

    public var kickerText: String {
        let formattedRange = ScheduleTimeFormatter.formatTimeRangeTo12Hour(timeRange)
        if let shiftNumber {
            if formattedRange.isEmpty {
                return String(format: "SHIFT %02d", shiftNumber)
            }
            return String(format: "SHIFT %02d · %@", shiftNumber, formattedRange)
        } else {
            if formattedRange.isEmpty {
                return "DEEP FOCUS"
            }
            return "DEEP FOCUS · \(formattedRange)"
        }
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Row 1: Prominent Eyebrow Pill + Add Step Action
            HStack(alignment: .center) {
                // Eyebrow Pill
                HStack(spacing: 5) {
                    Image(systemName: theme.icon)
                        .font(.system(size: 11, weight: .bold))

                    Text(kickerText)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .tracking(0.5)
                        .textCase(.uppercase)
                }
                .foregroundStyle(theme.accent)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(
                    Capsule()
                        .fill(AppColors.surface)
                        .overlay(
                            Capsule().stroke(theme.border, lineWidth: 1)
                        )
                )

                Spacer()

                // + Add Step Action
                Button {
                    #if os(iOS)
                    let generator = UIImpactFeedbackGenerator(style: .light)
                    generator.impactOccurred()
                    #endif
                    onAddStep()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                            .font(.system(size: 11, weight: .bold))

                        Text("Add Step")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                    }
                    .foregroundStyle(theme.accent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .fill(AppColors.surface)
                            .overlay(
                                Capsule().stroke(theme.border.opacity(0.8), lineWidth: 1)
                            )
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Add step to \(title)")
            }

            // Row 2: Visual Accent Anchor + Major Section Title
            HStack(alignment: .center, spacing: 8) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(theme.accent)
                    .frame(width: 3.5, height: 22)

                Text(title)
                    .font(.system(size: 21, weight: .bold, design: .rounded))
                    .foregroundStyle(AppColors.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)

                Spacer()
            }

            // Row 3: Subtitle Description & Themed Progress Badge
            if !subtitle.isEmpty || totalCount > 0 {
                HStack(alignment: .center, spacing: 8) {
                    if !subtitle.isEmpty {
                        Text(subtitle)
                            .font(AppTypography.subheadline)
                            .foregroundStyle(AppColors.textSecondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.9)
                    }

                    Spacer(minLength: 6)

                    if totalCount > 0 {
                        if completedCount == totalCount {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 10, weight: .heavy))
                                Text("\(completedCount)/\(totalCount) completed")
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                            }
                            .foregroundStyle(Color.dynamic(light: Color(hex: "059669"), dark: AppColors.nightSage))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3.5)
                            .background(
                                Capsule()
                                    .fill(Color.dynamic(light: Color(hex: "ECFDF5"), dark: AppColors.nightPriorityLowBg))
                                    .overlay(Capsule().stroke(Color.dynamic(light: Color(hex: "A7F3D0"), dark: AppColors.nightBorder), lineWidth: 0.8))
                            )
                        } else {
                            HStack(spacing: 4) {
                                Text("\(completedCount)/\(totalCount) completed")
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                                    .monospacedDigit()
                            }
                            .foregroundStyle(theme.accent)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3.5)
                            .background(
                                Capsule()
                                    .fill(AppColors.surface)
                                    .overlay(Capsule().stroke(theme.border.opacity(0.8), lineWidth: 0.8))
                            )
                        }
                    }
                }
            }
        }
        .padding(AppSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                .fill(theme.background.opacity(0.85))
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                        .stroke(theme.border.opacity(0.7), lineWidth: 1)
                )
        )
    }
}
