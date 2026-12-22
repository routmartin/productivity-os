# Plan: iOS Claude Code Theme

## Status
Completed

## Specification
Primary behavioral source of truth:
- `docs/specs/ui/ios-claude-code-theme.md` (Proposed)

Acceptance criteria in scope:
- `AC-001` Claude Code Palette Precision
- `AC-002` Sleek TaskRowView & Task List
- `AC-003` TimeAnchorCardView Claude Styling
- `AC-004` Focus Screens Continuity
- `AC-005` Automated Test Verification

Supporting decisions and constraints:
- `AGENTS.md`: Coordinator delegates all `apps/**` edits to `ios-engineer`.
- Ensure Light mode remains 100% unaffected.

## Architecture & Implementation Steps

### Step 1: Update Dark Palette in `AppColors.swift` to Claude Code
**Status:** completed
- **File:** `apps/ios/ProductivityOS/Core/DesignSystem/AppColors.swift`
- **Spec/AC:** `AC-001`
- **Behavior:**
  - `nightCanvas`: `#1A1A18` (Claude warm base charcoal)
  - `nightSurface`: `#262624` (Claude dark stone card)
  - `nightSurfaceElevated`: `#32322E` (Claude elevated chip)
  - `nightBorder`: `#383834` (Claude subtle stone border)
  - `nightTextPrimary`: `#FAF9F5` (Anthropic Cream)
  - `nightTextSecondary`: `#A39E93` (Claude muted stone)
  - `nightTextTertiary`: `#6E6A62` (Claude subdued stone)
  - `nightAccent`: `#D97757` (Claude signature Burnt Orange)
  - `nightAccentDark`: `#BF5B3B` (Claude deep burnt orange)
  - `nightGold`: `#E8C47C` (Claude warm amber)
  - `nightSage`: `#7EC699` (Claude soft muted green)
  - `cozyCanvasDark`: update to `#1A1A18`
  - `cozyAccent`: update to `#D97757`
  - `flapCardDark`: update to `#262624`
  - `flapTextLight`: update to `#FAF9F5`

### Step 2: Harmonize Task Components & Priority Badges
**Status:** completed
- **Files:**
  - `apps/ios/ProductivityOS/Core/DesignSystem/Components/TaskRowView.swift`
  - `apps/ios/ProductivityOS/Features/Tasks/TasksView.swift`
  - `apps/ios/ProductivityOS/Core/DesignSystem/Components/TaskDateSegmentBar.swift`
- **Spec/AC:** `AC-002`
- **Behavior:**
  - Align task rows, search bar, and segment pills with the crisp `#262624` and `#383834` surfaces.
  - Priority pills calibrated to Claude syntax palette:
    - High: `#3D2520` background, `#F4845F` text
    - Medium: `#3B321D` background, `#E8C47C` text
    - Low: `#223326` background, `#7EC699` text

### Step 3: Align TimeAnchorCardView & Focus Experience
**Status:** completed
- **Files:**
  - `apps/ios/ProductivityOS/Core/DesignSystem/Components/TimeAnchorCardView.swift`
  - `apps/ios/ProductivityOS/Features/Focus/FocusPreparationView.swift`
  - `apps/ios/ProductivityOS/Features/Focus/ActiveFocusView.swift`
  - `apps/ios/ProductivityOS/Features/Focus/FocusCompletionView.swift`
  - `apps/ios/ProductivityOS/Features/Focus/MiniFocusBarView.swift`
- **Spec/AC:** `AC-003`, `AC-004`
- **Behavior:**
  - Ensure clock radial glow uses `#D97757` at 0.12 opacity.
  - Primary button CTA uses Claude Burnt Orange gradient (`#D97757` $\rightarrow$ `#BF5B3B`).
  - Active focus view, preparation chips, and completion view adopt the warm charcoal and burnt orange palette.

### Step 4: Verification & Test Execution
**Status:** completed
- **Files:**
  - `apps/ios/ProductivityOSTests/AppThemeTests.swift`
- **Spec/AC:** `AC-005`
- **Behavior:**
  - Update any token assertions in tests.
  - Run `swift test --package-path apps/ios` to verify all 227+ tests pass.

## Change History
- Initial plan authored for Claude Code theme transformation.
- Implementation completed and verified with all 227 tests passing.
