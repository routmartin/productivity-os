# iOS Focus Direct Start & Enhanced Focus UX

## Status
Approved

## Problem
In the current iOS implementation:
1. Tapping a task in `TasksView` or `TimeAnchorCardView` opens `FocusPreparationView` sheet, forcing the user to tap "Start Focus" a second time, even when the task already has a configured duration estimate (`estimatedDurationMinutes`). This adds unnecessary friction to entering a focus state.
2. `FocusDuration.fromEstimatedMinutes` only checks the 6 rigid presets (`[15, 30, 45, 60, 90, 120]`) and falls back to `.unlimited` for any other positive duration (e.g. 25m, 50m).
3. In `ActiveFocusView`, the close button (`xmark`) invokes `cancelFocus()`, instantly destroying the user's active session if they just wanted to navigate back to check other tabs.
4. There is no minimized state or floating mini-player bar when a session is active in the background.

## Goal
1. **Direct Focus Start**: When a task has an estimated duration (`task.estimatedDurationMinutes > 0`), tapping the task immediately starts the focus session and transitions directly into `ActiveFocusView`.
2. **Untimed Fallback**: For tasks without an estimated duration (`nil` or `<= 0`), present `FocusPreparationView` so the user can select an intentional duration.
3. **Preserve Arbitrary Durations**: Update `FocusDuration.fromEstimatedMinutes` to return `FocusDuration(totalSeconds: minutes * 60)` for any positive minute value.
4. **Safe Minimization & Mini Player**:
   - Change top bar close button in `ActiveFocusView` to a Minimize button (`chevron.down`).
   - Tapping Minimize (or swipe-dismissing the sheet) dismisses the full-screen cover while keeping the timer running.
   - In `MainTabView`, render a floating Mini Focus Bar right above the tab bar when a session is running or paused, showing task title, countdown, play/pause button, and tap-to-expand.
5. **Safe Cancellation**: The "Stop" button in `ActiveFocusView` prompts with a confirmation alert before cancelling to avoid accidental loss of focus data.

## User Story
As an iOS user:
- I want to start a focus session immediately with 1 tap when my task has a known duration, so that I can get into deep work with zero friction.
- I want to minimize my active timer to look at my schedule or other tasks without accidentally cancelling my session.
- I want a persistent mini-bar showing my focus progress so I can quickly return to full-screen or pause/resume at any time.

## Rules
1. If `task.estimatedDurationMinutes` is positive, tapping the task starts the session immediately without displaying `FocusPreparationView`.
2. If `task.estimatedDurationMinutes` is `nil` or `<= 0`, tapping the task displays `FocusPreparationView`.
3. Minimizing `ActiveFocusView` must NEVER pause or cancel the timer.
4. Stopping an active session must present a confirmation dialog ("Stop Focus Session?").
5. The Mini Focus Bar must only appear when a session is in `.running` or `.paused` state and `ActiveFocusView` is not presented.

## Acceptance Criteria

### AC-001 — Direct Focus Start for Tasks with Duration
Given a task with `estimatedDurationMinutes > 0`
When the user taps the task in `TasksView` or `TimeAnchorCardView`
Then `FocusSessionViewModel.startFocus()` is immediately invoked with that duration
And `ActiveFocusView` is presented
And `FocusPreparationView` is NOT displayed

### AC-002 — Preparation Fallback for Untimed Tasks
Given a task with `estimatedDurationMinutes == nil` or `<= 0`
When the user taps the task
Then `FocusPreparationView` is presented allowing duration selection
And tapping "Start Focus" begins the session

### AC-003 — Arbitrary Duration Preservation
Given any positive minute estimate (e.g. 25, 50, 75)
When `FocusDuration.fromEstimatedMinutes(minutes)` is called
Then it returns a `FocusDuration` with `totalSeconds == minutes * 60` rather than `.unlimited`

### AC-004 — Non-Destructive Minimization
Given an active focus session in `ActiveFocusView`
When the user taps the Minimize button (`chevron.down`)
Then `ActiveFocusView` is dismissed
And the timer continues running in the background without pausing or cancelling

### AC-005 — Floating Mini Focus Bar
Given a focus session is `.running` or `.paused` and `ActiveFocusView` is dismissed
When viewing `MainTabView`
Then a floating mini focus player bar is displayed above the tab bar
And it displays the task title, live countdown timer, and a play/pause toggle
And tapping the mini bar expands `ActiveFocusView` back to full screen

### AC-006 — Stop Confirmation Dialog
Given an active focus session in `ActiveFocusView`
When the user taps "Stop"
Then a confirmation alert is displayed
And confirming stops and cancels the session; cancelling dismisses the alert without stopping

## Change History
- Initial Approved spec for Direct Focus Start and Enhanced Focus UX.
