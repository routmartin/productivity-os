import SwiftUI

/// Floating mini-player bar displayed above the tab bar when a focus session
/// is running or paused in the background (Spec AC-005).
public struct MiniFocusBarView: View {
    @Bindable var viewModel: FocusSessionViewModel
    let onExpand: () -> Void

    @State private var isPulsing = false

    public init(
        viewModel: FocusSessionViewModel,
        onExpand: @escaping () -> Void = {}
    ) {
        self.viewModel = viewModel
        self.onExpand = onExpand
    }

    private var isPaused: Bool {
        viewModel.sessionState.state == .paused
    }

    private var taskTitle: String {
        viewModel.selectedTask?.title ?? "Focus session"
    }

    public var body: some View {
        HStack(spacing: AppSpacing.sm) {
            // Status Indicator (pulsing accent dot when running, amber when paused)
            statusIndicator

            // Task Title (truncated if long)
            Text(taskTitle)
                .font(AppTypography.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(AppColors.nightTextPrimary)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Live remaining time text
            Text(viewModel.timerDisplayText)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(isPaused ? AppColors.nightGold : AppColors.nightAccent)

            // Play/Pause icon button with haptic feedback
            playPauseButton
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: AppRadius.pill, style: .continuous)
                .fill(AppColors.nightSurface)
                .overlay(
                    RoundedRectangle(cornerRadius: AppRadius.pill, style: .continuous)
                        .stroke(AppColors.nightBorder, lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.25), radius: 12, x: 0, y: 4)
        )
        .contentShape(RoundedRectangle(cornerRadius: AppRadius.pill))
        .onTapGesture {
            onExpand()
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Active focus session: \(taskTitle), \(viewModel.timerDisplayText) remaining")
        .accessibilityHint("Double tap to expand to full screen")
    }

    private var statusIndicator: some View {
        Circle()
            .fill(isPaused ? AppColors.nightGold : AppColors.nightAccent)
            .frame(width: 8, height: 8)
            .scaleEffect(isPaused ? 1.0 : (isPulsing ? 1.25 : 0.85))
            .opacity(isPaused ? 1.0 : (isPulsing ? 1.0 : 0.5))
            .animation(
                isPaused
                    ? .default
                    : .easeInOut(duration: 1.0).repeatForever(autoreverses: true),
                value: isPulsing
            )
            .onAppear {
                if !isPaused {
                    isPulsing = true
                }
            }
            .onChange(of: isPaused) { _, paused in
                isPulsing = !paused
            }
    }

    private var playPauseButton: some View {
        Button {
            Haptics.light()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                if isPaused {
                    viewModel.resumeFocus()
                } else {
                    viewModel.pauseFocus()
                }
            }
        } label: {
            Image(systemName: isPaused ? "play.fill" : "pause.fill")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color.white)
                .frame(width: 32, height: 32)
                .background(
                    Circle()
                        .fill(isPaused ? AppColors.nightAccentFill : Color.white.opacity(0.18))
                )
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isPaused ? "Resume focus" : "Pause focus")
    }
}

#Preview {
    ZStack {
        AppColors.canvas.ignoresSafeArea()
        MiniFocusBarView(
            viewModel: FocusSessionViewModel(
                state: SampleData.makeRunningFocusState()
            )
        )
        .padding()
    }
}
