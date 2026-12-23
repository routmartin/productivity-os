import SwiftUI

/// Habit node with interactive checkbox toggle and streak counter (Spec AC-002, AC-005).
public struct ScheduleHabitNodeView: View {
    public let node: ScheduleNode
    public var onToggleCompletion: (() -> Void)?
    public var onTap: (() -> Void)?

    public init(
        node: ScheduleNode,
        onToggleCompletion: (() -> Void)? = nil,
        onTap: (() -> Void)? = nil
    ) {
        self.node = node
        self.onToggleCompletion = onToggleCompletion
        self.onTap = onTap
    }

    private var isCompleted: Bool {
        node.completed ?? false
    }

    private var streakCount: Int {
        node.streak ?? 0
    }

    public var body: some View {
        Button {
            onTap?()
        } label: {
            HStack(spacing: 12) {
                // Icon / Avatar
                ZStack {
                    RoundedRectangle(cornerRadius: AppRadius.sm, style: .continuous)
                        .fill(isCompleted ? AppColors.success.opacity(0.12) : AppColors.primaryTint)
                        .frame(width: 36, height: 36)

                    Image(systemName: ScheduleHabitIcon.resolve(node.icon))
                        .font(.system(size: 16))
                        .foregroundStyle(isCompleted ? AppColors.success : AppColors.primary)
                }

                // Details
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .center, spacing: 6) {
                        Text(node.title)
                            .font(AppTypography.headline)
                            .foregroundStyle(AppColors.textPrimary)
                            .strikethrough(isCompleted, color: AppColors.textSecondary)

                        // Streak flame badge adjacent to title
                        if streakCount > 0 {
                            HStack(spacing: 3) {
                                Text("🔥")
                                    .font(.system(size: 11))
                                Text("\(streakCount)d")
                                    .font(AppTypography.captionSmall)
                                    .fontWeight(.bold)
                            }
                            .foregroundStyle(Color.dynamic(light: Color(hex: "EA580C"), dark: AppColors.nightAccent))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(
                                Capsule()
                                    .fill(Color.dynamic(light: Color(hex: "FFEDD5"), dark: AppColors.nightMorningBg))
                            )
                        }

                        Spacer()
                    }

                    if let subtitle = node.subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(AppTypography.captionSmall)
                            .foregroundStyle(AppColors.textSecondary)
                            .lineLimit(1)
                    }

                    // Noticeable Time & Duration Badges
                    if node.time != nil || node.durationMinutes != nil {
                        HStack(spacing: 6) {
                            if let time = node.time {
                                HStack(spacing: 4) {
                                    Image(systemName: "clock.fill")
                                        .font(.system(size: 11, weight: .bold))
                                    Text(ScheduleTimeFormatter.formatTo12Hour(time))
                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                        .monospacedDigit()
                                }
                                .foregroundStyle(isCompleted ? AppColors.success : AppColors.primary)
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(isCompleted ? AppColors.success.opacity(0.12) : AppColors.primaryTint)
                                        .overlay(
                                            Capsule()
                                                .stroke(isCompleted ? AppColors.success.opacity(0.3) : AppColors.primary.opacity(0.2), lineWidth: 0.8)
                                        )
                                )
                                .lineLimit(1)
                                .fixedSize(horizontal: true, vertical: false)
                            }

                            if let duration = node.durationMinutes {
                                HStack(spacing: 4) {
                                    Image(systemName: "hourglass")
                                        .font(.system(size: 10, weight: .bold))
                                    Text("\(duration)m")
                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                        .monospacedDigit()
                                }
                                .foregroundStyle(Color.dynamic(light: Color(hex: "334155"), dark: AppColors.nightTextSecondary))
                                .padding(.horizontal, 9)
                                .padding(.vertical, 4)
                                .background(
                                    Capsule()
                                        .fill(Color.dynamic(light: Color(hex: "F1F5F9"), dark: AppColors.nightSurfaceElevated))
                                        .overlay(
                                            Capsule()
                                                .stroke(Color.dynamic(light: Color(hex: "CBD5E1"), dark: AppColors.nightBorder), lineWidth: 0.8)
                                        )
                                )
                                .lineLimit(1)
                                .fixedSize(horizontal: true, vertical: false)
                            }

                            Spacer()
                        }
                        .padding(.top, 2)
                    }
                }

                // Interactive Checkbox Button (trailing for easier reach)
                Button {
                    #if os(iOS)
                    let feedback = UINotificationFeedbackGenerator()
                    feedback.notificationOccurred(isCompleted ? .warning : .success)
                    #endif
                    onToggleCompletion?()
                } label: {
                    ZStack {
                        Circle()
                            .stroke(isCompleted ? AppColors.success : Color.dynamic(light: Color(hex: "CBD5E1"), dark: AppColors.nightBorder), lineWidth: 2)
                            .frame(width: 28, height: 28)

                        if isCompleted {
                            Circle()
                                .fill(AppColors.success)
                                .frame(width: 28, height: 28)

                            Image(systemName: "checkmark")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    }
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
            .padding(AppSpacing.md)
            .background(
                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                    .fill(isCompleted ? Color.dynamic(light: Color(hex: "F7FBF8"), dark: AppColors.nightCompletedBg) : AppColors.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                            .stroke(isCompleted ? AppColors.success.opacity(0.3) : AppColors.surfaceBorder, lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.03), radius: 6, x: 0, y: 2)
            )
        }
        .buttonStyle(.plain)
    }
}
