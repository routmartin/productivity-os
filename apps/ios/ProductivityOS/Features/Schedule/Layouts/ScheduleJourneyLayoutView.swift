import SwiftUI

/// Serpentine Journey layout: 4-phase narrative S-flow with fluid illuminated curves (Spec AC-001).
public struct ScheduleJourneyLayoutView: View {
    @Bindable public var viewModel: ScheduleViewModel
    public var onSelectNode: (ScheduleNode) -> Void
    public var onAddStepInPhase: (SchedulePhaseId) -> Void

    public init(
        viewModel: ScheduleViewModel,
        onSelectNode: @escaping (ScheduleNode) -> Void,
        onAddStepInPhase: @escaping (SchedulePhaseId) -> Void
    ) {
        self.viewModel = viewModel
        self.onSelectNode = onSelectNode
        self.onAddStepInPhase = onAddStepInPhase
    }

    private var displayedPhases: [SchedulePhase] {
        viewModel.phases.filter { $0.id != .deepFocus }
    }

    public var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(displayedPhases.enumerated()), id: \.element.id) { phaseIndex, phase in
                journeyPhaseCard(phase: phase, phaseNumber: phaseIndex + 1)
                    .id(phase.id)

                if phaseIndex < displayedPhases.count - 1 {
                    serpentinePhaseConnector(isReversed: phaseIndex % 2 == 1)
                        .padding(.vertical, 6)
                }
            }
        }
    }

    private func journeyPhaseCard(phase: SchedulePhase, phaseNumber: Int) -> some View {
        let phaseNodes = viewModel.nodes.filter { $0.phase == phase.id }
        let completedCount = phaseNodes.filter { $0.completed ?? false }.count
        let totalCount = phaseNodes.count
        let theme = phase.id.shiftTheme

        return VStack(alignment: .leading, spacing: 10) {
            ScheduleShiftHeaderView(
                phase: phase,
                shiftNumber: phaseNumber,
                completedCount: completedCount,
                totalCount: totalCount,
                onAddStep: { onAddStepInPhase(phase.id) }
            )

            // Child nodes indented with vertical guide rail and circular connector dots (AC-003)
            if !phaseNodes.isEmpty {
                VStack(spacing: 8) {
                    ForEach(phaseNodes) { node in
                        HStack(alignment: .center, spacing: 6) {
                            ZStack {
                                Circle()
                                    .fill(theme.accent)
                                    .frame(width: 5, height: 5)
                            }
                            .frame(width: 8)

                            renderNode(node: node)
                        }
                    }
                }
                .padding(.leading, 6)
                .background(alignment: .leading) {
                    Rectangle()
                        .fill(theme.accent.opacity(0.35))
                        .frame(width: 2)
                        .padding(.leading, 6 + 3)
                        .padding(.top, -10)
                }
            } else {
                HStack(alignment: .center, spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(theme.accent.opacity(0.5))
                            .frame(width: 5, height: 5)
                    }
                    .frame(width: 8)

                    Button {
                        onAddStepInPhase(phase.id)
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus.circle")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(theme.accent)

                            Text("No steps scheduled · Tap to add first step")
                                .font(AppTypography.captionSmall)
                                .foregroundStyle(AppColors.textSecondary)

                            Spacer()
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                                .fill(AppColors.surface)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AppRadius.md, style: .continuous)
                                        .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                                        .foregroundStyle(theme.border.opacity(0.8))
                                )
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.leading, 6)
                .background(alignment: .leading) {
                    Rectangle()
                        .fill(theme.accent.opacity(0.35))
                        .frame(width: 2)
                        .padding(.leading, 6 + 3)
                        .padding(.top, -10)
                }
            }
        }
    }

    private func serpentinePhaseConnector(isReversed: Bool) -> some View {
        HStack {
            if isReversed {
                Spacer()
            }

            VStack(spacing: 2) {
                Circle()
                    .fill(AppColors.primary.opacity(0.6))
                    .frame(width: 4, height: 4)

                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [AppColors.primary, Color.dynamic(light: Color(hex: "C4B5FD"), dark: AppColors.nightAccentDark)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 3, height: 16)

                Circle()
                    .fill(Color.dynamic(light: Color(hex: "C4B5FD"), dark: AppColors.nightAccentDark))
                    .frame(width: 4, height: 4)
            }
            .padding(.horizontal, 20)

            if !isReversed {
                Spacer()
            }
        }
    }

    @ViewBuilder
    private func renderNode(node: ScheduleNode) -> some View {
        Group {
            switch node.type {
            case .anchor:
                ScheduleAnchorNodeView(
                    node: node,
                    isOverflowing: viewModel.isOverflowing,
                    onTap: { onSelectNode(node) }
                )
            case .habit:
                ScheduleHabitNodeView(
                    node: node,
                    onToggleCompletion: { viewModel.toggleHabit(node.id) },
                    onTap: { onSelectNode(node) }
                )
            case .task:
                ScheduleActivityNodeView(
                    node: node,
                    onToggleFocus: {
                        if node.inFocus ?? false {
                            viewModel.stopFocus()
                        } else {
                            viewModel.startFocus(node.id)
                        }
                    },
                    onTap: { onSelectNode(node) }
                )
            case .recharge:
                ScheduleRechargeNodeView(
                    node: node,
                    onTap: { onSelectNode(node) }
                )
            }
        }
        .contextMenu {
            if node.type != .anchor {
                Button {
                    onSelectNode(node)
                } label: {
                    Label("Inspect & Edit Step", systemImage: "pencil")
                }

                Button(role: .destructive) {
                    viewModel.deleteNode(node.id)
                } label: {
                    Label("Delete from Today", systemImage: "trash")
                }
            }
        }
    }
}
