import SwiftUI

/// Top-level switcher within the Schedule screen between Routine and Deep Work blocks.
public enum ScheduleTab: String, CaseIterable, Identifiable, Sendable {
    case routine = "Routine"
    case deepWork = "Deep Work"
    public var id: String { rawValue }
}

/// Root Daily Schedule Link-Map view (Spec AC-001 through AC-009).
public struct ScheduleView: View {
    @State private var viewModel = ScheduleViewModel()
    @State private var selectedTab: ScheduleTab = .routine
    @State private var selectedNodeForDetail: ScheduleNode?
    @State private var isShowingAddStepSheet = false
    @State private var addStepTargetPhase: SchedulePhaseId = .morning
    @Namespace private var tabAnimation

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollViewReader { scrollProxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: AppSpacing.md) {
                        // Screen Header
                        headerSection

                        // Top Tab Switcher: Routine vs Deep Work
                        scheduleTabBar

                        if viewModel.graph == nil {
                            loadingSection
                        } else if selectedTab == .routine {
                            // Dedicated Journey Projection Layout (Morning, Afternoon, Bedtime)
                            ScheduleJourneyLayoutView(
                                viewModel: viewModel,
                                onSelectNode: { node in
                                    selectedNodeForDetail = node
                                },
                                onAddStepInPhase: { phase in
                                    addStepTargetPhase = phase
                                    isShowingAddStepSheet = true
                                }
                            )
                        } else {
                            // Dedicated Deep Work Section (.deepFocus phase nodes)
                            deepWorkSection
                                .id(SchedulePhaseId.deepFocus)
                        }
                    }
                    .padding(.horizontal, AppSpacing.lg)
                    .padding(.top, AppSpacing.sm)
                    .padding(.bottom, 100) // Clearance for floating bottom tab bar
                }
                .refreshable {
                    await viewModel.refresh()
                }
                .background(AppColors.canvas.ignoresSafeArea())
                #if os(iOS)
                .toolbar(.hidden, for: .navigationBar)
                #endif
                .task {
                    if case .idle = viewModel.loadState {
                        // First load: scrolling happens once the phases appear (below).
                        await viewModel.loadData()
                    } else {
                        try? await Task.sleep(nanoseconds: 250_000_000)
                        scrollToActivePhase(proxy: scrollProxy)
                    }
                }
                .task {
                    // The bedtime estimate depends on the clock, so keep it current.
                    while !Task.isCancelled {
                        viewModel.recalculateBedtime()
                        try? await Task.sleep(nanoseconds: 60_000_000_000)
                    }
                }
                .onChange(of: viewModel.phases.isEmpty) { _, isEmpty in
                    if !isEmpty {
                        Task { @MainActor in
                            try? await Task.sleep(nanoseconds: 50_000_000)
                            scrollToActivePhase(proxy: scrollProxy)
                        }
                    }
                }
                .onChange(of: selectedTab) { _, _ in
                    scrollToActivePhase(proxy: scrollProxy)
                    Task { @MainActor in
                        try? await Task.sleep(nanoseconds: 50_000_000)
                        scrollToActivePhase(proxy: scrollProxy)
                    }
                }
                .sheet(item: $selectedNodeForDetail) { node in
                    ScheduleNodeDetailSheet(
                        node: node,
                        onToggleHabit: {
                            viewModel.toggleHabit(node.id)
                            // Refresh inspection state
                            if let updated = viewModel.nodes.first(where: { $0.id == node.id }) {
                                selectedNodeForDetail = updated
                            }
                        },
                        onToggleFocus: {
                            if node.inFocus ?? false {
                                viewModel.stopFocus()
                            } else {
                                viewModel.startFocus(node.id)
                            }
                            if let updated = viewModel.nodes.first(where: { $0.id == node.id }) {
                                selectedNodeForDetail = updated
                            }
                        },
                        onDelete: {
                            viewModel.deleteNode(node.id)
                        },
                        onUpdate: { payload in
                            Task {
                                _ = try? await viewModel.updateStep(id: node.id, payload: payload)
                                if let updated = viewModel.nodes.first(where: { $0.id == node.id }) {
                                    selectedNodeForDetail = updated
                                }
                            }
                        }
                    )
                }
                .sheet(isPresented: $isShowingAddStepSheet) {
                    ScheduleAddStepSheet(initialPhase: addStepTargetPhase) { payload in
                        Task {
                            await viewModel.addStep(payload)
                        }
                    }
                }
            }
        }
    }

    private var scheduleTabBar: some View {
        HStack(spacing: 2) {
            ForEach(ScheduleTab.allCases) { tab in
                let isSelected = selectedTab == tab
                Button {
                    withAnimation(AppMotion.spring) {
                        selectedTab = tab
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: tab == .routine ? "sun.max.fill" : "brain.head.profile")
                            .font(.system(size: 13, weight: .semibold))
                        Text(tab.rawValue)
                            .font(.system(size: 13, weight: isSelected ? .bold : .medium))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 38)
                    .background {
                        if isSelected {
                            // Hand-drawn selected pill: ink outline + solid offset shadow (ios-schedule-planner-buddy AC-001)
                            ZStack {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(AppColors.textPrimary)
                                    .offset(x: 2, y: 2)
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(AppColors.surface)
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(AppColors.textPrimary, lineWidth: 2)
                            }
                            .matchedGeometryEffect(id: "active_schedule_tab", in: tabAnimation)
                        }
                    }
                    .foregroundStyle(isSelected ? AppColors.primary : AppColors.textSecondary)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
            }
        }
        .padding(4)
        .background(AppColors.canvasSecondary)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(AppColors.textPrimary, lineWidth: 2)
        )
    }

    /// Shown until there is a schedule to draw, so a slow request never looks like an empty day.
    private var loadingSection: some View {
        VStack(spacing: AppSpacing.sm) {
            if case .failed(let message) = viewModel.loadState {
                Text(message)
                    .font(AppTypography.subheadline)
                    .foregroundStyle(AppColors.textSecondary)
                    .multilineTextAlignment(.center)
                Button("Try again") {
                    Task { await viewModel.refresh() }
                }
            } else {
                ProgressView()
                Text("Loading your schedule…")
                    .font(AppTypography.subheadline)
                    .foregroundStyle(AppColors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, AppSpacing.lg)
    }

    private var deepWorkSection: some View {
        let deepFocusNodes = viewModel.nodes.filter { $0.phase == .deepFocus }
        let phase = viewModel.phases.first(where: { $0.id == .deepFocus })
        let title = phase?.title ?? SchedulePhaseId.deepFocus.defaultTitle
        let subtitle = phase?.subtitle ?? SchedulePhaseId.deepFocus.defaultSubtitle
        let timeRange = phase?.timeRange ?? SchedulePhaseId.deepFocus.defaultTimeRange
        let completedCount = deepFocusNodes.filter { $0.completed ?? false }.count
        let totalCount = deepFocusNodes.count
        let theme = SchedulePhaseId.deepFocus.shiftTheme

        return VStack(alignment: .leading, spacing: 10) {
            ScheduleShiftHeaderView(
                phaseId: .deepFocus,
                title: title,
                subtitle: subtitle,
                timeRange: timeRange,
                shiftNumber: nil,
                completedCount: completedCount,
                totalCount: totalCount,
                onAddStep: {
                    addStepTargetPhase = .deepFocus
                    isShowingAddStepSheet = true
                }
            )

            // Child nodes indented with vertical guide rail and circular connector dots (AC-003)
            if deepFocusNodes.isEmpty {
                HStack(alignment: .center, spacing: 6) {
                    ZStack {
                        Circle()
                            .fill(theme.accent.opacity(0.5))
                            .frame(width: 5, height: 5)
                    }
                    .frame(width: 8)

                    VStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 26))
                            .foregroundStyle(theme.accent)
                            .padding(.top, 8)

                        Text("No Deep Work Steps Scheduled")
                            .font(AppTypography.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(AppColors.textPrimary)

                        Text("Add focused task blocks or recharge pauses to protect deep work.")
                            .font(AppTypography.captionSmall)
                            .foregroundStyle(AppColors.textSecondary)
                            .multilineTextAlignment(.center)

                        Button {
                            addStepTargetPhase = .deepFocus
                            isShowingAddStepSheet = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "plus")
                                    .font(.system(size: 11, weight: .bold))
                                Text("Add first step")
                                    .font(.system(size: 12, weight: .bold))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(theme.fill))
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 4)
                        .padding(.bottom, 8)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AppSpacing.sm)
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
                .padding(.leading, 6)
                .background(alignment: .leading) {
                    Rectangle()
                        .fill(theme.accent.opacity(0.35))
                        .frame(width: 2)
                        .padding(.leading, 6 + 3)
                        .padding(.top, -10)
                }
            } else {
                VStack(spacing: 8) {
                    ForEach(deepFocusNodes) { node in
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
                    onTap: { selectedNodeForDetail = node }
                )
            case .habit:
                ScheduleHabitNodeView(
                    node: node,
                    onToggleCompletion: { viewModel.toggleHabit(node.id) },
                    onTap: { selectedNodeForDetail = node }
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
                    onTap: { selectedNodeForDetail = node }
                )
            case .recharge:
                ScheduleRechargeNodeView(
                    node: node,
                    onTap: { selectedNodeForDetail = node }
                )
            }
        }
        .contextMenu {
            if node.type != .anchor {
                Button {
                    selectedNodeForDetail = node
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

    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 3) {
                Text(todayDateFormatted)
                    .font(AppTypography.caption)
                    .fontWeight(.bold)
                    .foregroundStyle(AppColors.primary)
                    .textCase(.uppercase)

                Text("Daily Link-Map")
                    .font(AppTypography.largeTitle)
                    .foregroundStyle(AppColors.textPrimary)

                Text(selectedTab == .routine ? "Morning-to-bedtime unified circadian trajectory" : "Dedicated deep focus & cognitive recovery blocks")
                    .font(AppTypography.subheadline)
                    .foregroundStyle(AppColors.textSecondary)
            }

            Spacer(minLength: 8)

            // Planner buddy mirrors today's progress on the selected tab (ios-schedule-planner-buddy AC-002/003)
            SchedulePlannerBuddyView(mood: buddyMood)
                .frame(width: 60, height: 62)
                .animation(AppMotion.standard, value: buddyMood)

            Button {
                addStepTargetPhase = selectedTab == .deepWork ? .deepFocus : .morning
                isShowingAddStepSheet = true
            } label: {
                // Hand-drawn + button: ink outline + solid offset shadow (ios-schedule-planner-buddy AC-004)
                ZStack {
                    Circle()
                        .fill(AppColors.textPrimary)
                        .frame(width: 44, height: 44)
                        .offset(x: 3, y: 3)

                    Circle()
                        .fill(AppColors.primaryFill)
                        .frame(width: 44, height: 44)

                    Circle()
                        .strokeBorder(AppColors.textPrimary, lineWidth: 2)
                        .frame(width: 44, height: 44)

                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.white)
                }
                .padding(.trailing, 3)
                .padding(.bottom, 3)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Add step")
        }
    }

    private var buddyMood: PlannerBuddyMood {
        PlannerBuddyMood.mood(for: viewModel.nodes, tab: selectedTab)
    }

    private var todayDateFormatted: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        return formatter.string(from: Date())
    }

    private func scrollToActivePhase(proxy: ScrollViewProxy, animated: Bool = true) {
        let targetId: SchedulePhaseId = selectedTab == .deepWork ? .deepFocus : viewModel.currentCircadianPhase()
        if animated {
            withAnimation(AppMotion.spring) {
                proxy.scrollTo(targetId, anchor: .top)
            }
        } else {
            proxy.scrollTo(targetId, anchor: .top)
        }
    }
}
