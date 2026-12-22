# Plan: iOS Claude Approachable Cozy Theme Redesign

## Status
Completed

## Specification
Primary behavioral source of truth:
- [ios-claude-approachable-cozy-theme.md](file:///Users/metamartin/Documents/RoutMartin/productivity-os/docs/specs/ui/ios-claude-approachable-cozy-theme.md) (Proposed)
- Figma Reference: "Claude redesign concept - Approachable Intelligence" (node-id: 1-518)

Acceptance criteria in scope:
- `AC-001` Claude Approachable Cozy Foundation Tokens
- `AC-002` AppTheme Integration & Appearance Selection
- `AC-003` Tasks Tab & Component Styling
- `AC-004` Schedule, Goals & Mooas Flip Clock Continuity
- `AC-005` Automated Test Verification

Supporting decisions and constraints:
- `AGENTS.md`: The Coordinator MUST NEVER edit `apps/**` directly. Implementation is delegated to `@ios-engineer`.
- Preserve 100% of the verified Claude Code dark mode behavior (`#1A1A18` charcoal, `#262624` stone surfaces, `#D97757` burnt orange).
- Human Approval Gate: This plan must be approved by the human before executing Phase 3.

## Architectural Decisions

- **D1: Light Theme Replacement vs. Selectable Option**:
  - *Recommendation (Option A)*: Overhaul the default `.light` mode in `AppColors.swift` directly so that Light mode *is* Claude Approachable Cozy. This pairs the daytime "Claude Approachable Intelligence" (`#E6DFDA` parchment linen / `#EC8754` terracotta) with the nighttime "Claude Code" (`#1A1A18` dark charcoal / `#D97757` burnt orange), completely eliminating the outdated electric purple legacy palette.
  - *Option B*: Preserve legacy electric purple as "Classic Light" and add `.cozyLight` as a distinct 4th enum case in `AppTheme`.
  - *Status*: Open for Human Confirmation.

- **D2: High-Contrast Card Surface Token**:
  - Primary cards use `#EDE9E5` (Light Warm Ivory Cream). High-contrast inner containers or focal cards use `#FAF8F5` or pure `#FFFFFF`.
  - *Status*: Recommended `#EDE9E5` for cards with `#FAF8F5` high contrast accents.

- **D3: Secondary Input / Search Field Hex**:
  - Use `#DFD9D4` (Warm Stone / Taupe) as the standard `canvasSecondary` token for search bar fields, segmented bar tracks, and filter chip backgrounds, with `#D0CBC9` subtle rims.

## Agent Delegation Matrix

| Agent | Target Slice | Owned Files / Scope | Verification Command | Dispatch Brief |
| :--- | :--- | :--- | :--- | :--- |
| `@ios-engineer` | Slice 1 | `apps/ios/ProductivityOS/Core/DesignSystem/AppColors.swift`<br>`apps/ios/ProductivityOS/Core/DesignSystem/AppTheme.swift`<br>`apps/ios/ProductivityOS/Core/Extensions/Color+Hex.swift` | `swift test --package-path apps/ios` | Update foundation tokens to Claude Approachable Cozy hexes |
| `@ios-engineer` | Slice 2 | `apps/ios/ProductivityOS/Core/DesignSystem/Components/**`<br>`apps/ios/ProductivityOS/Features/Tasks/**`<br>`apps/ios/ProductivityOS/Features/Schedule/**`<br>`apps/ios/ProductivityOS/Features/Goals/**` | `swift test --package-path apps/ios` | Harmonize task rows, search bars, schedule nodes, goals, and clock components |
| `@ios-engineer` | Slice 3 | `apps/ios/ProductivityOSTests/AppThemeTests.swift` | `swift test --package-path apps/ios` | Add unit tests for light mode token resolution and run full test suite |
| `@code-reviewer` | Slice 4 | `git diff` | `./scripts/agent-review.sh` | Independent audit against specs, ADR-006, and visual tokens |

## Step-by-Step Implementation Tasks

### Step 1: Foundation Tokens & Color Calibration in `AppColors.swift`
**Status:** pending
- **File:** `apps/ios/ProductivityOS/Core/DesignSystem/AppColors.swift`
- **Spec/AC:** `AC-001`
- **Behavior:**
  - Update `Color.dynamic(light: ..., dark: ...)` tokens for light appearance:
    - `canvas`: `Color(hex: "E6DFDA")` (Claude Warm Linen / Parchment Oatmeal)
    - `canvasSecondary`: `Color(hex: "DFD9D4")` (Warm Stone / Taupe)
    - `surface`: `Color(hex: "EDE9E5")` (Light Warm Ivory Cream)
    - `surfaceBorder`: `Color(hex: "D0CBC9")` (Subtle Warm Stone Rim)
    - `primary`: `Color(hex: "EC8754")` (Claude Vibrant Terracotta)
    - `primaryDark`: `Color(hex: "D97757")` (Deeper Terracotta Pressed)
    - `primaryTint`: `Color(hex: "FBECE5")` (Warm Terracotta Wash)
    - `primaryGradient`: `LinearGradient(colors: [Color(hex: "EC8754"), Color(hex: "D97757")], ...)`
    - `textPrimary`: `Color(hex: "1D1B1A")` (Warm Near-Black Charcoal)
    - `textSecondary`: `Color(hex: "686868")` (Muted Graphite)
    - `textTertiary`: `Color(hex: "9B9692")` (Subdued Sand Gray)
  - Calibrate Priority Badge Tokens for Light mode:
    - High: text `Color(hex: "EC8754")`, bg `Color(hex: "FBECE5")`
    - Medium: text `Color(hex: "D9822B")`, bg `Color(hex: "FEF3C7")`
    - Low: text `Color(hex: "608558")`, bg `Color(hex: "E8EFE5")`
  - Calibrate Cozy Clock / Desk Tokens:
    - `cozyCanvasLight`: `Color(hex: "E6DFDA")`
    - `cozyAccent`: `Color(hex: "EC8754")`
    - `cozyAccentTint`: `Color(hex: "FBECE5")`
    - `flapCardLight`: `Color(hex: "FAF8F5")`
    - `flapCardBorder`: `Color(hex: "D0CBC9")`
    - `flapTextDark`: `Color(hex: "1D1B1A")`

### Step 2: Harmonize AppTheme & Profile Appearance Row
**Status:** pending
- **Files:**
  - `apps/ios/ProductivityOS/Core/DesignSystem/AppTheme.swift`
  - `apps/ios/ProductivityOS/Features/Profile/ProfileView.swift`
- **Spec/AC:** `AC-002`
- **Behavior:**
  - Ensure `AppTheme` cleanly maps `.light` to `.light` color scheme, `.cozyNight` to `.dark`, and `.system` to `nil`.
  - Display user-friendly labels in `ProfileView` ("Cozy Light", "Cozy Night (Claude Code)", "System").
  - Confirm persistence under `AppTheme.storageKey` (`"app_theme_preference"`).

### Step 3: Redesign Tasks Tab & Component Styling
**Status:** pending
- **Files:**
  - `apps/ios/ProductivityOS/Features/Tasks/TasksView.swift`
  - `apps/ios/ProductivityOS/Core/DesignSystem/Components/TaskRowView.swift`
  - `apps/ios/ProductivityOS/Core/DesignSystem/Components/TaskDateSegmentBar.swift`
  - `apps/ios/ProductivityOS/Core/DesignSystem/Components/StatusFilterChipsView.swift`
- **Spec/AC:** `AC-003`
- **Behavior:**
  - In `TasksView.swift`: ensure search container uses `#DFD9D4` background and `#D0CBC9` border in light mode.
  - In `TaskRowView.swift`: verify task cards render with `#EDE9E5` card surface, `#D0CBC9` stroke, `#1D1B1A` title, `#686868` subtitle, and `#FBECE5` icon pill with `#EC8754` icon.
  - In `TaskDateSegmentBar.swift`: ensure segment track uses `#DFD9D4` with `#EDE9E5` active pill and `#1D1B1A` active text.
  - In `StatusFilterChipsView.swift`: ensure filter chips use `#FBECE5` selected tint with `#EC8754` text and border.

### Step 4: Harmonize Schedule, Goals & Mooas Flip Clock Continuity
**Status:** pending
- **Files:**
  - `apps/ios/ProductivityOS/Features/Schedule/ScheduleView.swift`
  - `apps/ios/ProductivityOS/Features/Schedule/Components/ScheduleShiftHeaderView.swift`
  - `apps/ios/ProductivityOS/Features/Goals/GoalsView.swift`
  - `apps/ios/ProductivityOS/Core/DesignSystem/Components/TimeAnchorCardView.swift`
  - `apps/ios/ProductivityOS/Core/DesignSystem/Components/MooasFlipClockView.swift`
- **Spec/AC:** `AC-004`
- **Behavior:**
  - In `ScheduleView.swift` & `ScheduleShiftHeaderView.swift`: ensure day background resolves to `#E6DFDA` and shift cards integrate warmly.
  - In `GoalsView.swift`: ensure goal cards, milestone rows, and progress rings use `#EDE9E5` cards with `#EC8754` progress strokes.
  - In `TimeAnchorCardView.swift`: ensure Today tab clock card uses `#EDE9E5` surface with `#D0CBC9` border rim, `#1D1B1A` clock text, and `#EC8754` gradient CTA.
  - In `MooasFlipClockView.swift`: verify `.naturalBeech` theme uses natural oak pedestal (`#D7A878` / `#C49563`), `#FAF8F5` flap cards with `#D0CBC9` borders, and `#1D1B1A` mechanical charcoal digits.

### Step 5: Test Verification & Suite Execution
**Status:** pending
- **File:** `apps/ios/ProductivityOSTests/AppThemeTests.swift`
- **Spec/AC:** `AC-005`
- **Behavior:**
  - Add test methods in `AppThemeTests.swift` resolving `AppColors` foundation tokens under `UITraitCollection(userInterfaceStyle: .light)` and verifying exact match with Figma node 1:518 hexes:
    - Canvas: `#E6DFDA`
    - Surface: `#EDE9E5`
    - CanvasSecondary: `#DFD9D4`
    - SurfaceBorder: `#D0CBC9`
    - Primary: `#EC8754`
    - PrimaryDark: `#D97757`
    - PrimaryTint: `#FBECE5`
    - TextPrimary: `#1D1B1A`
    - TextSecondary: `#686868`
    - TextTertiary: `#9B9692`
    - Priority High: Text `#EC8754`, Bg `#FBECE5`
    - Priority Medium: Text `#D9822B`, Bg `#FEF3C7`
    - Priority Low: Text `#608558`, Bg `#E8EFE5`
  - Run full test suite: `swift test --package-path apps/ios` to confirm all 232+ tests pass with zero regressions.

## Traceability Matrix

| Acceptance Criteria | Implementation Step | Target Files | Verification Test / Suite |
| :--- | :--- | :--- | :--- |
| **AC-001** (Foundation Tokens) | Step 1 | `AppColors.swift` | `AppThemeTests.testClaudeApproachableCozyColorTokens` |
| **AC-002** (AppTheme & Profile) | Step 2 | `AppTheme.swift`, `ProfileView.swift` | `AppThemeTests.testAppThemeCasesCountAndOrder`, `testColorSchemeMapping` |
| **AC-003** (Tasks Tab & Pills) | Step 3 | `TasksView.swift`, `TaskRowView.swift`, `TaskDateSegmentBar.swift` | `TasksViewModelTests`, `TaskRowViewTests` |
| **AC-004** (Schedule, Goals & Clock) | Step 4 | `ScheduleView.swift`, `GoalsView.swift`, `TimeAnchorCardView.swift`, `MooasFlipClockView.swift` | `ScheduleShiftThemeTests`, `TodayViewModelTests` |
| **AC-005** (Automated Tests) | Step 5 | `AppThemeTests.swift` | `swift test --package-path apps/ios` (all 232+ tests PASS) |

## QA Verification Commands

```bash
# 1. Typecheck & test the iOS package
swift test --package-path apps/ios

# 2. Run independent review script once implementation milestone completes
./scripts/agent-review.sh
```

## Completion Checklist

- [ ] `AppColors.swift` foundation tokens updated to Claude Approachable Cozy Figma hexes.
- [ ] Priority badge tokens updated for High (`#EC8754`), Medium (`#D9822B`), Low (`#608558`).
- [ ] `AppTheme.swift` and `ProfileView.swift` updated for seamless theme switching.
- [ ] `TaskRowView`, `TaskDateSegmentBar`, and `TasksView` components styled to warm linen & stone.
- [ ] `ScheduleView`, `GoalsView`, and `MooasFlipClockView` verified for light mode continuity.
- [ ] `AppThemeTests.swift` updated with resolution tests for all Claude Approachable Cozy tokens.
- [ ] Full test suite executes cleanly with 0 failures (`swift test --package-path apps/ios`).
