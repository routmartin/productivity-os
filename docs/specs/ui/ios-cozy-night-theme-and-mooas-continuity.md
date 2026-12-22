# iOS Cozy Night Theme & Mooas Desk Material Continuity

## Status
Approved

## Problem
Currently, the iOS app is locked to light mode (`.preferredColorScheme(.light)` in `ProfileView`), with only the active focus timer (`ActiveFocusView`) adopting a dark Mooas desk theme. The Today view (`TimeAnchorCardView` and `TasksView`) uses stark light surfaces, causing jarring visual contrast when transitioning into focus sessions at night. Additionally, the Appearance setting in `ProfileView` is a static placeholder without functional switching.

## Goal
1. **Appearance Preference**: Implement functional theme management (`Light`, `Cozy Night`, `Automatic`, `System`) backed by `UserDefaults` via `AppTheme`. `Automatic` switches to Light at 7:00 AM and to Cozy Night at 7:00 PM local time without an app restart.
2. **Mooas Desk Material Continuity**: Redesign the Today tab's `TimeAnchorCardView` and Today execution cards in Cozy Night mode with dark walnut surfaces, subtle split-flap mechanical aesthetics, candlelight cream typography, warm terracotta accents, and a soft desk lamp radial glow.
3. **Execution Screen Cohesion**: Harmonize `FocusPreparationView` and `FocusCompletionView` with the Mooas desk aesthetic so that the entire preparation $\rightarrow$ active focus $\rightarrow$ completion loop feels like a cohesive physical desk instrument.

## User Story
As an iOS user:
- I want to choose between Light, Cozy Night, Automatic, and System appearance in Settings.
- I want Automatic to use light mode from 7 AM and cozy dark mode after 7 PM automatically.
- When in Cozy Night mode, I want the Today view and Focus screens to feel warm, calming, and cozy like a wooden desk with a lamp, so that working in the evening is gentle on my eyes.

## Rules
1. `AppTheme` supports 4 modes: `light` ("Light"), `cozyNight` ("Cozy Night"), `automatic` ("Automatic"), and `system` ("System"). `Automatic` is the default preference.
2. User's choice persists across app launches via `UserDefaults` key `"app_theme_preference"`.
3. `Automatic` resolves using local wall-clock time: `[07:00, 19:00)` → Light; `[19:00, 07:00)` → Cozy Night. It updates live at 7 AM and 7 PM and refreshes when the app becomes active.
4. When Cozy Night is active (or System resolves to dark):
   - Today view's `TimeAnchorCardView` uses smoked dark walnut backgrounds (`#1E1B19`), warm wood bevel highlights, and candlelight cream digits (`#F5ECE1`).
   - The clock header features a subtle ambient desk lamp radial glow (`#D97443` at 0.08 opacity).
   - Action buttons and active state pills use warm terracotta (`#D97443`) and golden amber (`#F59E0B`).
5. Light mode appearance remains completely unchanged and pristine.
6. All theme changes take effect immediately without requiring an app restart.

## Acceptance Criteria

### AC-001 — Functional Appearance Selector in Profile
Given the user navigates to the "Me" (Profile) tab
When they interact with the Appearance row
Then a theme selector (`Light`, `Cozy Night`, `Automatic`, `System`) is presented
And selecting an option immediately persists to `UserDefaults` and updates the app's color scheme.

### AC-002 — AppTheme Resolution & Color Scheme Application
Given the user selects:
- `Light`: the root view applies `.light` color scheme.
- `Cozy Night`: the root view applies `.dark` color scheme and activates Cozy tokens.
- `Automatic`: the root view applies `.light` from 7:00 AM until 7:00 PM local time, and `.dark` (Cozy Night) from 7:00 PM until 7:00 AM, switching automatically at those boundaries.
- `System`: the root view follows the OS system color scheme.

### AC-003 — Mooas Desk Continuity in TimeAnchorCardView
Given Cozy Night mode is active
When viewing the Today tab
Then `TimeAnchorCardView` displays:
- Dark smoked walnut surface (`AppColors.nightSurface` / `#1E1B19`) with warm border stroke (`#3A322C`)
- Ambient lamp radial glow behind the live clock
- High-contrast candlelight cream typography (`#F5ECE1`)
- Warm terracotta (`AppColors.cozyAccent`) for "Open Focus Session" / "Start Focus" CTA and active status pills.

### AC-004 — Focus Preparation & Completion Cohesion
Given Cozy Night mode is active
When opening `FocusPreparationView` or `FocusCompletionView`
Then their surfaces, chips, and typography seamlessly match the Mooas desk palette (`cozyCanvasDark`, candlelight cream text, terracotta accents) rather than bright light canvas.

### AC-005 — Automated Test Verification
Given `ProductivityOSTests`
When running tests
Then unit tests verify `AppTheme` persistence, color scheme mapping, and visual token resolution.

## Change History
- Initial Proposed spec for Cozy Night Theme and Mooas Desk Material Continuity.
- Added `Automatic` appearance mode (default): light from 7:00 AM to 7:00 PM local time, Cozy Night from 7:00 PM to 7:00 AM, with live boundary switching.
