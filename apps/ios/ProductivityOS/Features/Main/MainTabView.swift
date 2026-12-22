#if os(iOS)
import SwiftUI

/// Main coordinator view with iOS 26 Liquid Glass tab bar.
public struct MainTabView: View {
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    @State private var selectedTab: AppTab = .schedule
    @State private var focusViewModel = FocusSessionViewModel()
    @State private var projectsViewModel = ProjectsViewModel()
    @State private var isShowingFocusSheet = false
    @State private var isFocusCoverPresented = false
    @State private var isShowingCompletionSheet = false
    @State private var didAppear = false

    public init() {}

    public var body: some View {
        ZStack(alignment: .bottom) {
            (colorScheme == .dark ? AppColors.nightCanvas : AppColors.canvas)
                .ignoresSafeArea()

            TabView(selection: $selectedTab) {
                Tab(AppTab.schedule.rawValue, image: AppTab.schedule.assetName, value: AppTab.schedule) {
                    ScheduleView()
                }

                Tab(AppTab.goals.rawValue, image: AppTab.goals.assetName, value: AppTab.goals) {
                    GoalsView()
                }

                Tab(AppTab.tasks.rawValue, image: AppTab.tasks.assetName, value: AppTab.tasks) {
                    TasksView(
                        projectsViewModel: projectsViewModel,
                        focusViewModel: focusViewModel,
                        onResumeFocus: {
                            focusViewModel.resumeFocus()
                            isFocusCoverPresented = true
                        },
                        onSelectTask: { task in
                            if let duration = task.estimatedDurationMinutes, duration > 0 {
                                focusViewModel.setSelectedTask(task)
                                focusViewModel.startFocus()
                                isFocusCoverPresented = true
                            } else {
                                focusViewModel.setSelectedTask(task)
                                isShowingFocusSheet = true
                            }
                        }
                    )
                }

                Tab(AppTab.me.rawValue, image: AppTab.me.assetName, value: AppTab.me) {
                    ProfileView()
                }
            }
            // Selected tab icon + label in brand clay (ios-schedule-planner-buddy AC-007)
            .tint(AppColors.primary)

            // Floating Mini Focus Bar rendered above the tab bar when a session is active but minimized
            if (focusViewModel.sessionState.state == .running || focusViewModel.sessionState.state == .paused) && !isFocusCoverPresented {
                MiniFocusBarView(
                    viewModel: focusViewModel,
                    onExpand: {
                        isFocusCoverPresented = true
                    }
                )
                .padding(.horizontal, AppSpacing.md)
                .padding(.bottom, 64)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: isFocusCoverPresented)
        .animation(.spring(response: 0.35, dampingFraction: 0.8), value: focusViewModel.sessionState.state)
        #if os(iOS)
        .fullScreenCover(isPresented: $isFocusCoverPresented) {
            ActiveFocusView(
                viewModel: focusViewModel,
                projectsViewModel: projectsViewModel,
                onMinimize: {
                    isFocusCoverPresented = false
                },
                onDismiss: {
                    isFocusCoverPresented = false
                }
            )
        }
        #else
        .sheet(isPresented: $isFocusCoverPresented) {
            ActiveFocusView(
                viewModel: focusViewModel,
                projectsViewModel: projectsViewModel,
                onMinimize: {
                    isFocusCoverPresented = false
                },
                onDismiss: {
                    isFocusCoverPresented = false
                }
            )
        }
        #endif
        .sheet(isPresented: $isShowingFocusSheet) {
            FocusPreparationView(
                viewModel: focusViewModel,
                projectsViewModel: projectsViewModel,
                onDismiss: {
                    isShowingFocusSheet = false
                }
            )
        }
        .sheet(
            isPresented: $isShowingCompletionSheet,
            onDismiss: {
                focusViewModel.resetToPreparing()
            }
        ) {
            FocusCompletionView(
                focusedDurationSeconds: focusViewModel.sessionState.elapsedSeconds(),
                taskTitle: focusViewModel.selectedTask?.title,
                projectName: focusViewModel.selectedTask.map { projectsViewModel.projectName(for: $0) } ?? nil
            ) {
                isShowingCompletionSheet = false
                focusViewModel.resetToPreparing()
                isShowingFocusSheet = false
            }
        }
        .onAppear {
            didAppear = true
        }
        .task {
            await focusViewModel.restoreActiveSession()
        }
        .onChange(of: focusViewModel.sessionState.state) { _, newState in
            if newState == .running || newState == .paused {
                if isShowingFocusSheet {
                    isShowingFocusSheet = false
                    Task { @MainActor in
                        try? await Task.sleep(nanoseconds: 200_000_000)
                        isFocusCoverPresented = true
                    }
                }
            } else if newState == .completed {
                isFocusCoverPresented = false
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 200_000_000)
                    isShowingCompletionSheet = true
                }
            } else if newState == .cancelled {
                isFocusCoverPresented = false
            }
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                focusViewModel.refreshClock()
            }
        }
        .onOpenURL { url in
            guard url.scheme == "productivityos" else { return }
            switch url.host {
            case "today", "schedule", "deepwork":
                selectedTab = .schedule
            case "focus":
                if focusViewModel.sessionState.state == .running || focusViewModel.sessionState.state == .paused {
                    isFocusCoverPresented = true
                } else {
                    isShowingFocusSheet = true
                }
            case "tasks":
                selectedTab = .tasks
            case "goals":
                selectedTab = .goals
            case "me", "profile":
                selectedTab = .me
            default:
                break
            }
        }
    }
}

#Preview {
    MainTabView()
}

/// Availability-safe wrapper for `tabBarMinimizeBehavior`, which is only
/// declared on macOS 26+. Keeps the iOS behavior identical.
private extension View {
    @ViewBuilder
    func tabBarMinimizeIfSupported() -> some View {
        if #available(macOS 26.0, *) {
            self.tabBarMinimizeBehavior(.onScrollDown)
        } else {
            self
        }
    }
}
#endif
