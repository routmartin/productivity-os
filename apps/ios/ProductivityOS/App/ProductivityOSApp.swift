import SwiftUI

@main
struct ProductivityOSApp: App {
    @State private var authSession = AuthSession.shared
    @AppStorage(AppTheme.storageKey) private var selectedTheme: AppTheme = .automatic
    @Environment(\.scenePhase) private var scenePhase
    @State private var themeDate = Date()

    private var effectiveTheme: AppTheme {
        selectedTheme.resolvedTheme(at: themeDate)
    }

    var body: some Scene {
        WindowGroup {
            // AuthSession is observable: login/logout flips the root automatically.
            Group {
                if authSession.isAuthenticated {
                    MainTabView()
                } else {
                    LoginView()
                }
            }
            .preferredColorScheme(effectiveTheme.colorScheme)
            .onAppear {
                refreshThemeNow()
            }
            .onChange(of: selectedTheme) { _, _ in
                refreshThemeNow()
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    refreshThemeNow()
                }
            }
            .task(id: selectedTheme) {
                await runThemeClock()
            }
        }
    }

    /// Applies the current resolved theme immediately and updates the state
    /// that drives SwiftUI's preferred color scheme.
    @MainActor
    private func refreshThemeNow() {
        let now = Date()
        let theme = selectedTheme.resolvedTheme(at: now)
        themeDate = now
        theme.applyToWindows(at: now)
    }

    /// Sleeps until the next 7 AM / 7 PM boundary in automatic mode so the
    /// app switches appearance without needing a relaunch.
    @MainActor
    private func runThemeClock() async {
        while !Task.isCancelled {
            refreshThemeNow()
            guard selectedTheme == .automatic,
                  let next = AppTheme.nextAutomaticTransition(after: Date()) else {
                return
            }
            let delay = max(0.1, next.timeIntervalSinceNow + 0.05)
            do {
                try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            } catch {
                return
            }
        }
    }
}
