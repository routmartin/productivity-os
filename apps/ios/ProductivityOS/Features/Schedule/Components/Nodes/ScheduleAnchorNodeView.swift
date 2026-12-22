import SwiftUI

/// Circadian Anchor milestone node (Wake Up or Bedtime Target)
public struct ScheduleAnchorNodeView: View {
    public let node: ScheduleNode
    public let isOverflowing: Bool
    public var onTap: (() -> Void)?

    public init(
        node: ScheduleNode,
        isOverflowing: Bool = false,
        onTap: (() -> Void)? = nil
    ) {
        self.node = node
        self.isOverflowing = isOverflowing
        self.onTap = onTap
    }

    private var isWake: Bool {
        node.anchorKind == "wake"
    }

    public var body: some View {
        Button {
            onTap?()
        } label: {
            HStack(spacing: 12) {
                // Milestone Icon
                ZStack {
                    Circle()
                        .fill(isWake ? Color.dynamic(light: Color(hex: "FFF7ED"), dark: Color(hex: "2D221C")) : (isOverflowing ? Color.dynamic(light: Color(hex: "FEF3C7"), dark: AppColors.nightPriorityMediumBg) : Color.dynamic(light: Color(hex: "EEF2FF"), dark: Color(hex: "222138"))))
                        .frame(width: 42, height: 42)

                    Image(systemName: isWake ? "sun.max.fill" : "moon.stars.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(isWake ? Color.dynamic(light: Color(hex: "EA580C"), dark: AppColors.nightAccent) : (isOverflowing ? AppColors.warning : Color.dynamic(light: Color(hex: "4F46E5"), dark: Color(hex: "818CF8"))))
                }

                VStack(alignment: .leading, spacing: 4) {
                    // Row 1: Title
                    Text(node.title)
                        .font(AppTypography.headline)
                        .foregroundStyle(AppColors.textPrimary)

                    // Row 2: Subtitle
                    if let subtitle = node.subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(AppTypography.captionSmall)
                            .foregroundStyle(AppColors.textSecondary)
                            .lineLimit(1)
                    }

                    // Row 3: Dedicated Time/Bedtime Target Badge Row (Full Width)
                    HStack(spacing: 6) {
                        if isWake {
                            HStack(spacing: 4) {
                                Image(systemName: "sunrise.fill")
                                    .font(.system(size: 11, weight: .bold))
                                Text(ScheduleTimeFormatter.formatTo12Hour(node.time ?? "06:30"))
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .monospacedDigit()
                            }
                            .foregroundStyle(Color.dynamic(light: Color(hex: "C2410C"), dark: AppColors.nightAccent))
                            .padding(.horizontal, 9)
                            .padding(.vertical, 4)
                            .background(
                                Capsule()
                                    .fill(Color.dynamic(light: Color(hex: "FFF7ED"), dark: Color(hex: "2D221C")))
                                    .overlay(
                                        Capsule()
                                            .stroke(Color.dynamic(light: Color(hex: "FDBA74"), dark: Color(hex: "5A331E")), lineWidth: 1)
                                    )
                            )
                            .lineLimit(1)
                            .fixedSize(horizontal: true, vertical: false)
                        } else {
                            if isOverflowing, let projected = node.projectedTime {
                                HStack(spacing: 4) {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .font(.system(size: 10, weight: .bold))
                                    Text(ScheduleTimeFormatter.formatTo12Hour(projected))
                                        .font(.system(size: 13, weight: .bold, design: .rounded))
                                        .monospacedDigit()
                                    if let overflow = node.overflowMinutes, overflow > 0 {
                                        Text("(+\(overflow)m overflow)")
                                            .font(.system(size: 11, weight: .bold, design: .rounded))
                                            .monospacedDigit()
                                    }
                                }
                                .foregroundStyle(Color.dynamic(light: Color(hex: "B45309"), dark: AppColors.nightGold))
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(Color.dynamic(light: Color(hex: "FEF3C7"), dark: AppColors.nightPriorityMediumBg))
                                        .overlay(
                                            Capsule()
                                                .stroke(Color.dynamic(light: Color(hex: "FCD34D"), dark: Color(hex: "6A5126")), lineWidth: 1)
                                        )
                                )
                                .lineLimit(1)
                                .fixedSize(horizontal: true, vertical: false)
                            } else {
                                HStack(spacing: 4) {
                                    Image(systemName: "moon.fill")
                                        .font(.system(size: 10, weight: .bold))
                                    Text(ScheduleTimeFormatter.formatTo12Hour(node.targetTime ?? "22:30"))
                                        .font(.system(size: 13, weight: .bold, design: .rounded))
                                        .monospacedDigit()
                                    Text("Target")
                                        .font(.system(size: 10, weight: .bold, design: .rounded))
                                        .padding(.leading, 1)
                                }
                                .foregroundStyle(Color.dynamic(light: Color(hex: "4338CA"), dark: Color(hex: "A5B4FC")))
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(Color.dynamic(light: Color(hex: "EEF2FF"), dark: Color(hex: "222138")))
                                        .overlay(
                                            Capsule()
                                                .stroke(Color.dynamic(light: Color(hex: "C7D2FE"), dark: Color(hex: "3C3B6B")), lineWidth: 1)
                                        )
                                )
                                .lineLimit(1)
                                .fixedSize(horizontal: true, vertical: false)
                            }
                        }

                        Spacer()
                    }
                    .padding(.top, 2)
                }
            }
            .padding(AppSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                    .fill(AppColors.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                            .stroke(
                                isWake ? Color.dynamic(light: Color(hex: "FDBA74").opacity(0.4), dark: Color(hex: "5A331E").opacity(0.6)) : (isOverflowing ? AppColors.warning.opacity(0.4) : Color.dynamic(light: Color(hex: "C7D2FE").opacity(0.4), dark: Color(hex: "3C3B6B").opacity(0.6))),
                                lineWidth: 1.5
                            )
                    )
                    .shadow(color: Color.black.opacity(0.04), radius: 6, x: 0, y: 2)
            )
        }
        .buttonStyle(.plain)
    }
}
