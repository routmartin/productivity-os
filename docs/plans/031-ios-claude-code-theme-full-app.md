# Plan: iOS Claude Code Theme Full App Rollout

## Status
Complete

## Specification
Primary behavioral source of truth:
- `docs/specs/ui/ios-claude-code-theme-full-app.md` (Approved)
- `docs/specs/ui/ios-claude-code-theme.md`

Acceptance criteria in scope:
- `AC-001` Dynamic Foundation Tokens: PASS
- `AC-002` Schedule Tab Full Theme Support: PASS
- `AC-003` Goals & Projects Tab Full Theme Support: PASS
- `AC-004` Modals & Detail Sheets: PASS
- `AC-005` Automated Test Verification: PASS

Supporting decisions and constraints:
- `AGENTS.md`: Coordinator delegates all `apps/**` edits to `ios-engineer`.
- Ensure Light mode remains 100% unaffected.

## Architecture & Implementation Steps

### Step 1: Implement Dynamic Color Tokens in `Color+Hex.swift` & `AppColors.swift`
**Status:** complete
- **Files:**
  - `apps/ios/ProductivityOS/Core/Extensions/Color+Hex.swift`
  - `apps/ios/ProductivityOS/Core/DesignSystem/AppColors.swift`
- **Spec/AC:** `AC-001`
- **Behavior:**
  - Add `Color.dynamic(light:dark:)` using `UIColor`/`NSColor` dynamic provider.
  - Make `AppColors.canvas`, `surface`, `surfaceBorder`, `canvasSecondary`, `textPrimary`, `textSecondary`, `textTertiary`, `primary`, `primaryDark`, `primaryTint`, and priority pill tokens dynamic so they automatically adapt across every view that uses them.

### Step 2: Harmonize Schedule Tab Components
**Status:** complete
- **Files:**
  - `apps/ios/ProductivityOS/Features/Schedule/Components/ScheduleShiftHeaderView.swift`
  - `apps/ios/ProductivityOS/Features/Schedule/Components/ScheduleBedtimeBanner.swift`
  - `apps/ios/ProductivityOS/Features/Schedule/Components/Nodes/ScheduleActivityNodeView.swift`
  - `apps/ios/ProductivityOS/Features/Schedule/Components/Nodes/ScheduleAnchorNodeView.swift`
  - `apps/ios/ProductivityOS/Features/Schedule/Components/Nodes/ScheduleHabitNodeView.swift`
  - `apps/ios/ProductivityOS/Features/Schedule/Components/Nodes/ScheduleRechargeNodeView.swift`
  - `apps/ios/ProductivityOS/Features/Schedule/Layouts/ScheduleJourneyLayoutView.swift`
  - `apps/ios/ProductivityOS/Features/Schedule/Sheets/ScheduleNodeDetailSheet.swift`
  - `apps/ios/ProductivityOS/Features/Schedule/Sheets/ScheduleAddStepSheet.swift`
  - `apps/ios/ProductivityOS/Features/Schedule/Sheets/ScheduleEditStepSheet.swift`
- **Spec/AC:** `AC-002`, `AC-004`
- **Behavior:**
  - In `ScheduleShiftHeaderView.swift`: updated `ScheduleShiftTheme.theme(for:)` to provide dark-aware background and border colors when in dark mode (`darkBackgroundHex` / `darkBorderHex` circadian tones).
  - In `ScheduleBedtimeBanner.swift`: ensured habit progress track and gradient adapt dynamically.
  - In schedule node views: eliminated hardcoded light pastel backgrounds and strokes; mapped them to dynamic tokens.
  - In `ScheduleNodeDetailSheet.swift`: made notes, delete action, habit completion, and duration timeline dynamically adaptive.
  - In `ScheduleAddStepSheet.swift` and `ScheduleEditStepSheet.swift`: updated icon chip selection backgrounds.

### Step 3: Verify Goals Tab & Sheets
**Status:** complete
- **Files:**
  - `apps/ios/ProductivityOS/Features/Goals/GoalsView.swift`
  - `apps/ios/ProductivityOS/Features/Goals/GoalDetailsView.swift`
  - `apps/ios/ProductivityOS/Features/Goals/ProjectDetailsView.swift`
  - `apps/ios/ProductivityOS/Features/Tasks/TaskEditSheet.swift`
- **Spec/AC:** `AC-003`, `AC-004`
- **Behavior:**
  - Verified `GoalsView`, `GoalDetailsView`, and `ProjectDetailsView` cards, progress rings, and milestone views utilize dynamic `AppColors.surface`, `AppColors.canvas`, `AppColors.primary`, and `AppColors.surfaceBorder`.
  - Verified `TaskEditSheet` presets and date selector buttons seamlessly adapt.

### Step 4: Verification & Test Execution
**Status:** complete
- **Files:**
  - `apps/ios/ProductivityOSTests/AppThemeTests.swift`
- **Spec/AC:** `AC-005`
- **Behavior:**
  - Added unit tests verifying dynamic resolution of foundation tokens (`Color.dynamic`, `AppColors` foundation tokens, and `ScheduleShiftTheme`) across light and dark appearances.
  - Ran `swift test --package-path apps/ios` to verify all 230 tests pass with zero regressions.

## Change History
- Implemented full app rollout of Claude Code theme per Plan 031.
