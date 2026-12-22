# iOS Claude Code Theme Full App Rollout

## Status
Approved

## Problem
Currently, the Claude Code theme (`#1A1A18` charcoal, `#262624` stone surfaces, `#FAF9F5` cream text, and `#D97757` burnt orange accents) is active in the Today tab and Focus loops, but other tabs—namely **Schedule**, **Goals & Projects**, and various detail sheets—still display light or pastel elements when dark appearance is selected.

## Goal
1. **Full-App Systemic Theme Engine**: Make foundational tokens in `AppColors.swift` (`canvas`, `surface`, `surfaceBorder`, `textPrimary`, `textSecondary`, `textTertiary`, `primary`, `primaryTint`, `primaryGradient`, priority pills) dynamically adaptive via `Color.dynamic(light:dark:)`.
2. **Schedule Tab Cohesion**: Update `ScheduleView`, `ScheduleShiftHeaderView`, `ScheduleJourneyLayoutView`, and node views so circadian shift cards, journey paths, and step sheets adopt the Claude dark stone and burnt orange styling in dark mode.
3. **Goals & Projects Tab Cohesion**: Harmonize `GoalsView`, `GoalDetailsView`, and `ProjectDetailsView` cards, progress rings, and milestone views.
4. **Detail Sheets & Modals**: Ensure `TaskEditSheet`, `ScheduleNodeDetailSheet`, `ScheduleAddStepSheet`, and `DevAPIRequestLogView` use dynamic dark stone styling without light leaks.
5. **Zero Light Mode Regressions**: Ensure 100% pixel-perfect preservation of the existing light theme when Light appearance is active.

## Architecture: Dynamic Semantic Tokens

```mermaid
flowchart TD
    A["MainTabView (.preferredColorScheme)"] --> B["Color.dynamic(light:dark:)"]
    B --> C["AppColors.canvas (#F8F7FC / #1A1A18)"]
    B --> D["AppColors.surface (Color.white / #262624)"]
    B --> E["AppColors.surfaceBorder (#ECEAF4 / #383834)"]
    B --> F["AppColors.textPrimary (#111026 / #FAF9F5)"]
    B --> G["AppColors.primary (#6C47FF / #D97757)"]
```

## Acceptance Criteria

### AC-001 — Dynamic Foundation Tokens
Given the user toggles between Light and Dark (Cozy Night / Claude) appearance
When referencing `AppColors.canvas`, `surface`, `surfaceBorder`, `textPrimary`, `textSecondary`, `primary`, or `primaryTint`
Then each token resolves automatically to the respective Light hex in light mode and Claude Code hex in dark mode.

### AC-002 — Schedule Tab Full Theme Support
Given dark appearance is active
When viewing `ScheduleView`
Then:
- Background is `#1A1A18`
- Shift headers (`ScheduleShiftHeaderView`) render with dark-calibrated shift themes
- Schedule node cards (`Activity`, `Anchor`, `Habit`, `Recharge`) render in `#262624` with `#383834` borders
- Step inspector sheet (`ScheduleNodeDetailSheet`) renders with dark background and cream typography.

### AC-003 — Goals & Projects Tab Full Theme Support
Given dark appearance is active
When viewing `GoalsView`, `GoalDetailsView`, and `ProjectDetailsView`
Then all goal cards, progress circles, and milestone rows render using Claude dark stone surfaces with cream text and burnt orange accents.

### AC-004 — Modals & Detail Sheets
Given dark appearance is active
When opening `TaskEditSheet`, `ScheduleAddStepSheet`, or `DevAPIRequestLogView`
Then sheets display dark stone surfaces with zero pure white card backgrounds.

### AC-005 — Automated Test Verification
Given `ProductivityOSTests`
When running tests
Then all unit tests pass with zero regressions.

## Change History
- Initial Approved spec for full-app Claude Code rollout.
