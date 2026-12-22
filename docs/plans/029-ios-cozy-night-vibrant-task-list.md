# Plan: iOS Vibrant Cozy Night Theme & Task List Restyling

## Status
Complete

## Specification
Primary behavioral source of truth:
- `docs/specs/ui/ios-cozy-night-vibrant-task-list.md` (Approved)
- `docs/specs/ui/ios-cozy-night-theme-and-mooas-continuity.md`

Acceptance criteria in scope:
- `AC-001` Lively Cozy Wood Color Calibration
- `AC-002` Theme-Aware TaskRowView
- `AC-003` Harmonized Search & Segment Control
- `AC-004` Automated Test Verification

Supporting decisions and constraints:
- `AGENTS.md`: Coordinator delegates all `apps/**` edits to `ios-engineer`.
- Ensure Light mode remains 100% unaffected.

## Architecture & Implementation Steps

### Step 1: Brighten & Enrich Cozy Night Tokens in `AppColors.swift`
**Status:** completed
- **File:** `apps/ios/ProductivityOS/Core/DesignSystem/AppColors.swift`
- **Spec/AC:** `AC-001`
- **Behavior:**
  - Update `nightCanvas` from `#161312` to `#201A16` (rich warm roasted walnut).
  - Update `nightSurface` from `#1F1B19` to `#2D241E` (warm smoked cedar).
  - Update `nightSurfaceElevated` to `#382C24` (golden-tinted warm oak).
  - Update `nightBorder` to `#4C3B31` (warm ember rim stroke).
  - Update `nightTextPrimary` to `#FAF4EB` (luminous candlelight cream).
  - Update `nightAccent` to `#E86C3B` (radiant sunset terracotta).
  - Update `nightGold` to `#F5A623` (vibrant honey amber).
  - Add cozy priority pill tokens: `nightPriorityHighBg`, `nightPriorityHighText`, etc.

### Step 2: Make `TaskRowView` Theme-Aware
**Status:** completed
- **File:** `apps/ios/ProductivityOS/Core/DesignSystem/Components/TaskRowView.swift`
- **Spec/AC:** `AC-002`
- **Behavior:**
  - Read `@Environment(\.colorScheme) private var colorScheme`.
  - When in dark mode:
    - Card background: `AppColors.nightSurface` with border `AppColors.nightBorder` (no more white card!).
    - Title: `AppColors.nightTextPrimary` (`#FAF4EB`).
    - Position number & Icon container: warm terracotta tint (`AppColors.nightAccent.opacity(0.18)`) with `AppColors.nightAccent` icon.
    - Metadata & stopwatch badges: warm taupe text on warm cedar pill.
    - Priority pills: warm dark cozy badge backgrounds with rich foreground text.

### Step 3: Update `TasksView` and `TaskDateSegmentBar`
**Status:** completed
- **Files:**
  - `apps/ios/ProductivityOS/Features/Tasks/TasksView.swift`
  - `apps/ios/ProductivityOS/Core/DesignSystem/Components/TaskDateSegmentBar.swift`
- **Spec/AC:** `AC-003`
- **Behavior:**
  - In `TasksView`:
    - Search input field: use `AppColors.nightSurface` and `AppColors.nightBorder` in dark mode (eliminate `Color.white`).
    - Section headers and icons: use `AppColors.nightTextPrimary` and `AppColors.nightAccent`.
  - In `TaskDateSegmentBar`:
    - Segment bar container: `AppColors.nightSurface` in dark mode.
    - Active selected segment pill: `AppColors.nightSurfaceElevated` with subtle warm shadow and `AppColors.nightAccent` text.

### Step 4: Verification & Regression Testing
**Status:** completed
- **Verification:**
  - Run `swift test --package-path apps/ios` to verify all 227+ tests pass.
  - Verify zero compiler warnings.

## Change History
- Initial plan authored to brighten the cozy palette and eliminate white cards from task lists.
