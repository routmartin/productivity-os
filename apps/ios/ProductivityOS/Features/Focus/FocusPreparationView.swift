import SwiftUI
import UserNotifications

/// Focus Preparation View matching `1. FOCUS PREPARATION` in `focsu-flow.png`
public struct FocusPreparationView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Bindable var viewModel: FocusSessionViewModel
    private let projectsViewModel: ProjectsViewModel
    private let onDismiss: () -> Void

    public init(
        viewModel: FocusSessionViewModel,
        projectsViewModel: ProjectsViewModel = ProjectsViewModel(),
        onDismiss: @escaping () -> Void = {}
    ) {
        self.viewModel = viewModel
        self.projectsViewModel = projectsViewModel
        self.onDismiss = onDismiss
    }

    private var isDark: Bool { colorScheme == .dark }

    private var resolvedProjectName: String? {
        guard let task = viewModel.selectedTask else { return nil }
        return projectsViewModel.projectName(for: task)
    }
    
    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppSpacing.lg) {
                // Top close button
                HStack {
                    Button(action: onDismiss) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(isDark ? AppColors.flapTextLight : AppColors.textPrimary)
                            .frame(width: 36, height: 36)
                            .background(isDark ? AppColors.nightSurfaceElevated : AppColors.surface)
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(isDark ? 0.2 : 0.06), radius: 6, x: 0, y: 2)
                    }
                    Spacer()
                }
                .padding(.top, AppSpacing.xs)
                
                // Hero Header with subtle illustration
                VStack(alignment: .leading, spacing: 6) {
                    Text("Ready to focus?")
                        .font(AppTypography.largeTitle)
                        .foregroundStyle(isDark ? AppColors.flapTextLight : AppColors.textPrimary)
                    
                    Text("You're about to protect your most valuable time.")
                        .font(AppTypography.subheadline)
                        .foregroundStyle(isDark ? AppColors.nightTextSecondary : AppColors.textSecondary)
                }
                
                // MARK: - Selected Task Card & Metadata
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text("SELECTED TASK")
                        .font(AppTypography.sectionHeader)
                        .foregroundStyle(isDark ? AppColors.nightAccent : AppColors.primary)
                    
                    if let task = viewModel.selectedTask {
                        TaskRowView(
                            title: task.title,
                            projectName: projectsViewModel.projectName(for: task),
                            priority: task.priority ?? .high,
                            iconName: "flag.fill"
                        )
                    }
                    
                    // Metadata Rows
                    VStack(spacing: 0) {
                        metadataRow(
                            icon: "hourglass",
                            label: "Estimated Focus Time",
                            value: viewModel.selectedTask.flatMap { task in
                                task.estimatedDurationMinutes.map { FocusDuration.format(minutes: $0) }
                            } ?? "—"
                        )
                        
                        Divider().background(isDark ? AppColors.nightBorder : AppColors.surfaceBorder)
                        
                        metadataRow(
                            icon: "folder",
                            label: "Project",
                            value: resolvedProjectName ?? "—"
                        )
                    }
                    .appCardStyle(
                        backgroundColor: isDark ? AppColors.nightSurface : AppColors.surface,
                        borderColor: isDark ? AppColors.nightBorder : AppColors.surfaceBorder,
                        cornerRadius: AppRadius.md
                    )
                }
                
                // MARK: - Focus Duration Selector Chips
                VStack(alignment: .leading, spacing: AppSpacing.sm) {
                    Text("FOCUS DURATION")
                        .font(AppTypography.sectionHeader)
                        .foregroundStyle(isDark ? AppColors.nightAccent : AppColors.primary)

                    // Mirrors the task estimate menu on web/API: 6 preset
                    // lengths plus "No estimate" (unlimited). Pre-selected
                    // chip matches the task's `estimatedDurationMinutes`.
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: AppSpacing.xs)], spacing: AppSpacing.xs) {
                        ForEach(FocusDuration.presets + [.unlimited]) { duration in
                            durationChip(for: duration)
                        }
                    }
                }
                
                // MARK: - Tip Card with Toggle
                HStack(spacing: AppSpacing.md) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 4) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(isDark ? AppColors.nightAccent : AppColors.primary)
                            Text("Tip")
                                .font(AppTypography.caption)
                                .fontWeight(.bold)
                                .foregroundStyle(isDark ? AppColors.nightAccent : AppColors.primary)
                        }
                        
                        Text("Turn on Do Not Disturb to minimize distractions and stay in the zone.")
                            .font(AppTypography.caption)
                            .foregroundStyle(isDark ? AppColors.nightTextSecondary : AppColors.textSecondary)
                            .lineLimit(2)
                    }
                    
                    Spacer()
                    
                    Toggle("", isOn: $viewModel.isDoNotDisturbEnabled)
                        .labelsHidden()
                        .tint(isDark ? AppColors.nightAccent : AppColors.primary)
                        .onChange(of: viewModel.isDoNotDisturbEnabled) { old, enabled in
                            #if os(iOS)
                            if enabled {
                                // Apple does not expose a public API to toggle system DND programmatically.
                                // Open OS Focus settings so the user can enable it directly.
                                if let url = URL(string: "App-Prefs:root=DO_NOT_DISTURB") ?? URL(string: "prefs:root=DO_NOT_DISTURB") {
                                    UIApplication.shared.open(url)
                                }
                            }
                            #endif
                        }
                }
                .padding(AppSpacing.md)
                .appCardStyle(
                    backgroundColor: isDark ? AppColors.nightSurface : AppColors.surface,
                    borderColor: isDark ? AppColors.nightBorder : AppColors.surfaceBorder,
                    cornerRadius: AppRadius.lg
                )
                
                // MARK: - Server sync feedback
                if let syncError = viewModel.syncErrorMessage {
                    HStack(spacing: AppSpacing.xs) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color(hex: "FF6B4A"))
                        Text(syncError)
                            .font(AppTypography.caption)
                            .foregroundStyle(isDark ? AppColors.nightTextSecondary : AppColors.textSecondary)
                        Spacer()
                    }
                    .padding(AppSpacing.sm)
                    .appCardStyle(
                        backgroundColor: isDark ? AppColors.nightSurface : AppColors.surface,
                        borderColor: isDark ? AppColors.nightBorder : AppColors.surfaceBorder,
                        cornerRadius: AppRadius.md
                    )
                }

                // MARK: - Primary Action Button
                AppButton(title: "Start Focus", icon: "play.fill", style: .primary) {
                    Haptics.light()
                    withAnimation(.easeInOut(duration: 0.4)) {
                        viewModel.startFocus()
                    }
                }
                .padding(.top, AppSpacing.sm)
            }
            .padding(AppSpacing.lg)
        }
        .background((isDark ? AppColors.cozyCanvasDark : AppColors.canvas).ignoresSafeArea())
        .onChange(of: viewModel.selectedTask?.id) { _, _ in
            // Re-sync the selected chip whenever the bound task changes
            // (e.g. user opens the screen with a different task already
            // attached to the view model).
            if let task = viewModel.selectedTask {
                viewModel.selectedDuration = FocusDuration.fromEstimatedMinutes(task.estimatedDurationMinutes)
            }
        }
    }

    @ViewBuilder
    private func durationChip(for duration: FocusDuration) -> some View {
        let isSelected = viewModel.selectedDuration == duration
        let chipBg = isSelected
            ? (isDark ? AppColors.nightAccent.opacity(0.2) : AppColors.primaryTint)
            : (isDark ? AppColors.nightSurface : AppColors.surface)
        let chipBorder = isSelected
            ? (isDark ? AppColors.nightAccent : AppColors.primary)
            : (isDark ? AppColors.nightBorder : AppColors.surfaceBorder)
        let fg = isSelected
            ? (isDark ? AppColors.nightAccent : AppColors.primary)
            : (isDark ? AppColors.flapTextLight : AppColors.textPrimary)
        let subFg = isSelected
            ? (isDark ? AppColors.nightAccent : AppColors.primary)
            : (isDark ? AppColors.nightTextSecondary : AppColors.textSecondary)

        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                viewModel.selectedDuration = duration
            }
        } label: {
            VStack(spacing: 4) {
                if duration.isUnlimited {
                    Image(systemName: "infinity")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(fg)
                } else {
                    Text(duration.title)
                        .font(AppTypography.headline)
                        .foregroundStyle(fg)
                        .multilineTextAlignment(.center)
                }

                Text(duration.subtitle)
                    .font(AppTypography.captionSmall)
                    .foregroundStyle(subFg)
            }
            .frame(width: 80)
            .frame(height: 68)
            .background(chipBg)
            .clipShape(RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                    .stroke(chipBorder, lineWidth: isSelected ? 2 : 1)
            )
            .overlay(alignment: .topTrailing) {
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(isDark ? AppColors.nightAccent : AppColors.primary)
                        .padding(6)
                }
            }
        }
        .buttonStyle(.plain)
    }
    
    private func metadataRow(icon: String, label: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(isDark ? AppColors.nightAccent : AppColors.primary)
                .frame(width: 24)
            
            Text(label)
                .font(AppTypography.subheadline)
                .foregroundStyle(isDark ? AppColors.flapTextLight : AppColors.textPrimary)
            
            Spacer()
            
            Text(value)
                .font(AppTypography.subheadline)
                .fontWeight(.medium)
                .foregroundStyle(isDark ? AppColors.nightTextSecondary : AppColors.textSecondary)
            
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(isDark ? AppColors.nightTextSecondary : AppColors.textTertiary)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm + 2)
    }
}

#Preview {
    FocusPreparationView(viewModel: FocusSessionViewModel())
}
