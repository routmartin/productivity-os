# Plan: iOS Focus Direct Start & Enhanced Focus UX

## Status
Complete

## Specification
Primary behavioral source of truth:
- `docs/specs/ios/focus-direct-start-and-ux.md` (Approved)
- `docs/specs/ios/focus-experience.md`
- `docs/specs/ios/focus-timer-ui.md`

Acceptance criteria in scope:
- `AC-001` Direct Focus Start for Tasks with Duration
- `AC-002` Preparation Fallback for Untimed Tasks
- `AC-003` Arbitrary Duration Preservation
- `AC-004` Non-Destructive Minimization
- `AC-005` Floating Mini Focus Bar
- `AC-006` Stop Confirmation Dialog

Supporting decisions and constraints:
- `AGENTS.md`: Coordinator delegates all `apps/**` edits to `ios-engineer`.
- iOS 17+ Swift 5.9 observation macros (`@Observable`).

## Architecture & Implementation Steps

### Step 1: Fix `FocusDuration.fromEstimatedMinutes`
**Status:** IMPLEMENTED
- **File:** `apps/ios/ProductivityOS/Models/FocusDuration.swift`
- **Spec/AC:** `AC-003`
- **Behavior:** Update `fromEstimatedMinutes` to return `FocusDuration(totalSeconds: minutes * 60)` if no preset exactly matches, rather than `.unlimited`.
- **Tests:** Added unit tests in `FocusTimerCalculationsTests.swift`.

### Step 2: Implement Direct Focus Start in `MainTabView` and `TasksView`
**Status:** IMPLEMENTED
- **Files:**
  - `apps/ios/ProductivityOS/Features/Main/MainTabView.swift`
  - `apps/ios/ProductivityOS/Features/Focus/FocusSessionViewModel.swift`
- **Spec/AC:** `AC-001`, `AC-002`
- **Behavior:**
  - In `MainTabView`, when `onSelectTask` is triggered:
    - If `task.estimatedDurationMinutes != nil && task.estimatedDurationMinutes! > 0`:
      - Set task on `focusViewModel`.
      - Immediately call `focusViewModel.startFocus()`.
      - Expand fullscreen cover directly (`isFocusCoverPresented = true`).
    - If `task.estimatedDurationMinutes == nil` or `<= 0`:
      - Set task on `focusViewModel`.
      - Set `isShowingFocusSheet = true` (`FocusPreparationView`).
- **Tests:** Added tests in `FocusExperienceTests.swift` validating direct-start behavior.

### Step 3: Implement Safe Minimization in `ActiveFocusView`
**Status:** IMPLEMENTED
- **File:** `apps/ios/ProductivityOS/Features/Focus/ActiveFocusView.swift`
- **Spec/AC:** `AC-004`, `AC-006`
- **Behavior:**
  - In top bar, replaced `xmark` with a Minimize button (`Image(systemName: "chevron.down")`).
  - Wired button to `onMinimize()` callback.
  - Tapping Minimize does not cancel or pause the timer.
  - In "Stop" button in `controlButtonsRow`, presented a `.confirmationDialog`: "Stop Focus Session? Are you sure you want to stop this session? Work done so far will be saved."
- **Tests:** Added tests in `FocusExperienceTests.swift` verifying minimization preserves running timer.

### Step 4: Implement Floating Mini Focus Bar in `MainTabView`
**Status:** IMPLEMENTED
- **Files:**
  - `apps/ios/ProductivityOS/Features/Focus/MiniFocusBarView.swift` (New component)
  - `apps/ios/ProductivityOS/Features/Main/MainTabView.swift`
- **Spec/AC:** `AC-005`
- **Behavior:**
  - Created `MiniFocusBarView`:
    - Shows pulsing active indicator / paused pill.
    - Shows task title.
    - Shows live countdown time text (`viewModel.timerDisplayText`).
    - Play/Pause toggle button with 44x44 HIG touch boundary.
    - Tap anywhere else expands to full screen `ActiveFocusView`.
  - In `MainTabView`:
    - Track `isFocusCoverPresented: Bool`.
    - When `focusViewModel.sessionState.state == .running || .paused` AND `!isFocusCoverPresented`:
      - Displays `MiniFocusBarView` anchored above the bottom `TabView`.
- **Tests:** Added tests in `FocusExperienceTests.swift`.

### Step 5: Verification & Regression Testing
**Status:** IMPLEMENTED
- **Verification:**
  - Ran `swift test --package-path apps/ios` verifying all 220 tests pass.
  - Zero compiler warnings and clean architecture.
  - Code review PASSED.

## Out of Scope for This Plan
- Backend changes to focus session API (already complete and stabilized in ADR-008).
- macOS Companion app redesign (macOS uses separate menu bar popover).

## Change History
- Initial plan authored for Direct Focus Start and Enhanced Focus UX.
- Plan completed and verified with all tests passing.
