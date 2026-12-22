#if os(iOS)
import SwiftUI

/// Profile view with theme switching and developer tools
public struct ProfileView: View {
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage(AppTheme.storageKey) private var selectedTheme: AppTheme = .automatic
    @State private var authSession = AuthSession.shared
    @State private var currentQuote: DailyQuote = DailyQuote.quote()
    #if DEBUG && os(iOS)
    @State private var showDevLog = false
    #endif

    public init() {}

    private var isDark: Bool { colorScheme == .dark }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppSpacing.lg) {
                    headerSection

                    DailyQuoteCard(quote: currentQuote) {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            currentQuote = DailyQuote.nextQuote(after: currentQuote)
                        }
                    }

                    // Preferences Group
                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                        SectionHeaderView(title: "Preferences")

                        VStack(spacing: 0) {
                            settingRow(icon: "bell.badge", title: "Notifications", value: "Enabled")
                            Divider().background(isDark ? AppColors.nightBorder : AppColors.surfaceBorder)
                            appearanceRow
                            Divider().background(isDark ? AppColors.nightBorder : AppColors.surfaceBorder)
                            settingRow(icon: "waveform", title: "Focus Sounds", value: "Lo-Fi")
                        }
                        .appCardStyle(
                            backgroundColor: isDark ? AppColors.nightSurface : AppColors.surface,
                            borderColor: isDark ? AppColors.nightBorder : AppColors.surfaceBorder,
                            cornerRadius: AppRadius.md
                        )
                    }

                    // Developer Tools
                    #if DEBUG && os(iOS)
                    VStack(alignment: .leading, spacing: AppSpacing.sm) {
                        SectionHeaderView(title: "Developer Tools")

                        VStack(spacing: 0) {
                            developerRow(icon: "terminal", title: "API Request Log", value: "View requests") {
                                showDevLog = true
                            }
                        }
                        .appCardStyle(
                            backgroundColor: isDark ? AppColors.nightSurface : AppColors.surface,
                            borderColor: isDark ? AppColors.nightBorder : AppColors.surfaceBorder,
                            cornerRadius: AppRadius.md
                        )
                    }
                    #endif

                    // Sign out
                    AppButton(title: "Log Out", style: .secondary) {
                        Task {
                            await AuthService.shared.logout()
                        }
                    }
                    .padding(.top, AppSpacing.sm)
                }
                .padding(.horizontal, AppSpacing.lg)
                .padding(.top, AppSpacing.sm)
                .padding(.bottom, 100)
            }
            .background((isDark ? AppColors.nightCanvas : AppColors.canvas).ignoresSafeArea())
            #if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
            #if DEBUG && os(iOS)
            .sheet(isPresented: $showDevLog) {
                DevAPIRequestLogView()
            }
            #endif
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Profile")
                    .font(AppTypography.largeTitle)
                    .foregroundStyle(isDark ? AppColors.nightTextPrimary : AppColors.textPrimary)

                Text("Personalize your space and rhythm")
                    .font(AppTypography.subheadline)
                    .foregroundStyle(isDark ? AppColors.nightTextSecondary : AppColors.textSecondary)
            }
            Spacer()
        }
    }

    // MARK: - Rows

    private var appearanceRow: some View {
        Menu {
            Picker("Appearance", selection: $selectedTheme) {
                ForEach(AppTheme.allCases) { theme in
                    Label(theme.rawValue, systemImage: theme.iconName)
                        .tag(theme)
                }
            }
        } label: {
            HStack {
                Image(systemName: "moon.fill")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(isDark ? AppColors.nightAccent : AppColors.primary)
                    .frame(width: 28)

                Text("Appearance")
                    .font(AppTypography.subheadline)
                    .foregroundStyle(isDark ? AppColors.nightTextPrimary : AppColors.textPrimary)

                Spacer()

                Text(selectedTheme.rawValue)
                    .font(AppTypography.caption)
                    .foregroundStyle(isDark ? AppColors.nightTextSecondary : AppColors.textSecondary)

                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(isDark ? AppColors.nightTextSecondary : AppColors.textTertiary)
            }
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.sm + 2)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Appearance, currently \(selectedTheme.rawValue)")
    }

    private func developerRow(icon: String, title: String, value: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(isDark ? AppColors.nightAccent : AppColors.primary)
                    .frame(width: 28)

                Text(title)
                    .font(AppTypography.subheadline)
                    .foregroundStyle(isDark ? AppColors.nightTextPrimary : AppColors.textPrimary)

                Spacer()

                Text(value)
                    .font(AppTypography.caption)
                    .foregroundStyle(isDark ? AppColors.nightTextSecondary : AppColors.textSecondary)

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(isDark ? AppColors.nightTextSecondary : AppColors.textTertiary)
            }
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.sm + 2)
        }
    }

    private func settingRow(icon: String, title: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(isDark ? AppColors.nightAccent : AppColors.primary)
                .frame(width: 28)

            Text(title)
                .font(AppTypography.subheadline)
                .foregroundStyle(isDark ? AppColors.nightTextPrimary : AppColors.textPrimary)

            Spacer()

            Text(value)
                .font(AppTypography.caption)
                .foregroundStyle(isDark ? AppColors.nightTextSecondary : AppColors.textSecondary)

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(isDark ? AppColors.nightTextSecondary : AppColors.textTertiary)
        }
        .padding(.horizontal, AppSpacing.md)
        .padding(.vertical, AppSpacing.sm + 2)
    }

}

// MARK: - Daily Quote Card

private struct DailyQuoteCard: View {
    @Environment(\.colorScheme) private var colorScheme

    let quote: DailyQuote
    let onNextQuote: () -> Void

    private var isDark: Bool { colorScheme == .dark }
    private var accentColor: Color { isDark ? AppColors.nightAccent : AppColors.primary }

    var body: some View {
        VStack(alignment: .leading, spacing: AppSpacing.md) {
            HStack(spacing: AppSpacing.xs) {
                Image(systemName: "quote.opening")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(accentColor)

                Text("DAILY INSPIRATION")
                    .font(AppTypography.caption)
                    .fontWeight(.semibold)
                    .tracking(0.8)
                    .foregroundStyle(accentColor)

                Spacer()

                Button(action: onNextQuote) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(isDark ? AppColors.nightTextSecondary : AppColors.textSecondary)
                        .frame(width: 28, height: 28)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Next quote")
            }

            VStack(alignment: .leading, spacing: AppSpacing.sm) {
                Text(quote.text)
                    .font(.system(.body, design: .serif))
                    .lineSpacing(4)
                    .foregroundStyle(isDark ? AppColors.nightTextPrimary : AppColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Text("— \(quote.author)")
                    .font(AppTypography.caption)
                    .foregroundStyle(isDark ? AppColors.nightTextSecondary : AppColors.textSecondary)
            }
            .id(quote.id)
            .transition(.opacity)
        }
        .padding(AppSpacing.md)
        .appCardStyle(
            backgroundColor: isDark ? AppColors.nightSurface : AppColors.surface,
            borderColor: isDark ? AppColors.nightBorder : AppColors.surfaceBorder,
            cornerRadius: AppRadius.lg
        )
    }
}

// MARK: - Developer Tools entry

#Preview {
    ProfileView()
}
#endif
