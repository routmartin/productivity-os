# Plan: iOS Cozy Night Theme & Mooas Desk Material Continuity

## Status
Complete

## Specification
Primary behavioral source of truth:
- `docs/specs/ui/ios-cozy-night-theme-and-mooas-continuity.md` (Approved)
- `docs/specs/ios/focus-experience.md`
- `docs/specs/ios/focus-timer-ui.md`

Acceptance criteria in scope:
- `AC-001` Functional Appearance Selector in Profile
- `AC-002` AppTheme Resolution & Color Scheme Application
- `AC-003` Mooas Desk Continuity in TimeAnchorCardView
- `AC-004` Focus Preparation & Completion Cohesion
- `AC-005` Automated Test Verification

Supporting decisions and constraints:
- `AGENTS.md`: Coordinator delegates all `apps/**` edits to `ios-engineer`.
- Standard SwiftUI `@AppStorage` / `UserDefaults` persistence.

## Architecture & Implementation Steps

### Step 1: Create `AppTheme` & Semantic Color Tokens
**Status:** IMPLEMENTED
- **Files:**
  - `apps/ios/ProductivityOS/Core/DesignSystem/AppTheme.swift`
  - `apps/ios/ProductivityOS/Core/DesignSystem/AppColors.swift`
- **Spec/AC:** `AC-001`, `AC-002`
- **Behavior:**
  - Defined `AppTheme` enum with `.light`, `.cozyNight`, `.system`.
  - Added color scheme mapping: `colorScheme` returning `ColorScheme?` (`.light`, `.dark`, or `nil`).
  - Added semantic helper colors on `AppColors` for `nightCanvas`, `nightSurface`, `nightSurfaceElevated`, `nightBorder`, `nightTextPrimary`, `nightTextSecondary`, `nightAccent`, `nightGold`, `nightSage`.

### Step 2: Implement Appearance Picker in `ProfileView` & Wire to `MainTabView`
**Status:** IMPLEMENTED
- **Files:**
  - `apps/ios/ProductivityOS/Features/Profile/ProfileView.swift`
  - `apps/ios/ProductivityOS/Features/Main/MainTabView.swift`
- **Spec/AC:** `AC-001`, `AC-002`
- **Behavior:**
  - In `ProfileView`, transformed the "Appearance" row into an interactive `Menu` selecting `selectedTheme`.
  - In `MainTabView` (root), bound `@AppStorage(AppTheme.storageKey) private var selectedTheme: AppTheme = .system` and applied `.preferredColorScheme(selectedTheme.colorScheme)`.

### Step 3: Implement Mooas Desk Continuity in `TimeAnchorCardView`
**Status:** IMPLEMENTED
- **File:** `apps/ios/ProductivityOS/Core/DesignSystem/Components/TimeAnchorCardView.swift`
- **Spec/AC:** `AC-003`
- **Behavior:**
  - Evaluates `@Environment(\.colorScheme) private var colorScheme`.
  - In dark mode: applied smoked walnut background (`nightSurface`/`nightBorder`), ambient lamp radial glow behind live clock digits, candlelight cream digits (`flapTextLight`), taupe phase/metadata text, terracotta CTAs, and amber "UP NEXT" pill.

### Step 4: Harmonize `FocusPreparationView` and `FocusCompletionView`
**Status:** IMPLEMENTED
- **Files:**
  - `apps/ios/ProductivityOS/Features/Focus/FocusPreparationView.swift`
  - `apps/ios/ProductivityOS/Features/Focus/FocusCompletionView.swift`
- **Spec/AC:** `AC-004`
- **Behavior:**
  - Updated `FocusPreparationView` and `FocusCompletionView` to adapt gracefully to dark/cozy theme using `AppColors.cozyCanvasDark`, `AppColors.cozyAccent`, and `AppColors.flapTextLight`.

### Step 5: Unit Tests & Verification
**Status:** IMPLEMENTED
- **File:** `apps/ios/ProductivityOSTests/AppThemeTests.swift`
- **Spec/AC:** `AC-005`
- **Behavior:**
  - Tested `AppTheme` cases, `colorScheme` mapping, and JSON / rawValue serialization.
  - Ran `swift test --package-path apps/ios` verifying all 227 tests pass.
  - Independent code review completed with PASS verdict.

## Out of Scope for This Plan
- Restyling Goals tab and Schedule timeline nodes (scheduled for Phase 2 of theme rollout).
- Custom desktop soundscapes (focus lo-fi sounds).

## Change History
- Initial plan authored for Cozy Night Theme and Mooas Continuity.
- Implementation completed and verified with all 227 tests passing.
