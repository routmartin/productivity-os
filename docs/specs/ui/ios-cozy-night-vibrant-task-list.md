# iOS Vibrant Cozy Night Theme & Task List Restyling

## Status
Approved

## Problem
In the initial Cozy Night implementation:
1. The Task list rows (`TaskRowView`), Search bar, and segment pills (`TaskDateSegmentBar`) still rendered as pure white cards because `appCardStyle` and `TaskRowView` defaulted to `AppColors.surface` (`Color.white`) and purple accents (`AppColors.primary`). This created jarring white blocks in the dark mode task list.
2. The overall dark palette was too dark and lifeless (`#161312` and `#1F1B19` felt like flat pitch black), lacking warmth, depth, and energy.

## Goal
1. **Lively & Warm Wood Palette**: Brighten and enrich the Cozy Night baseline from pitch-black espresso to warm roasted walnut (`#201A16` canvas, `#2D241E` cards), with warm ember borders (`#4C3B31`), fiery terracotta accents (`#E86C3B`), honey amber glows (`#F5A623`), and luminous candlelight cream text (`#FAF4EB`).
2. **Theme-Aware Task List (`TaskRowView`)**: Restyle task rows, search bar, and date segment pills so they blend seamlessly into the warm wooden desk aesthetic in Cozy Night mode, with warm terracotta/amber icon containers, soft ember priority badges, and high-contrast cream typography.
3. **Adaptive Card Styling**: Update `appCardStyle` or `TaskRowView` to dynamically resolve between light surface (`Color.white`) and lively cozy wood surface (`#2D241E`) based on `@Environment(\.colorScheme)`.

## Rules
1. In Cozy Night mode (`colorScheme == .dark`), no task row, search input, or segment pill may display pure white backgrounds or cold purple tints.
2. Light mode appearance must remain 100% unaltered.
3. Typography in dark mode must achieve WCAG AAA contrast ratio with luminous candlelight cream (`#FAF4EB`) on warm walnut surfaces.

## Acceptance Criteria

### AC-001 — Lively Cozy Wood Color Calibration
Given Cozy Night mode is active
When rendering canvas, cards, and navigation elements
Then the palette uses warm roasted walnut (`#201A16` canvas, `#2D241E` card surface, `#4C3B31` ember border) with radiant terracotta (`#E86C3B`) and golden amber (`#F5A623`) accents.

### AC-002 — Theme-Aware TaskRowView
Given Cozy Night mode is active
When viewing task rows in `TasksView` or `TodayView`
Then each task row displays:
- Warm wood card surface (`#2D241E`) with subtle ember border (`#4C3B31`)
- Warm terracotta icon square and position number
- Luminous candlelight cream title (`#FAF4EB`)
- Warm taupe metadata text (`#B8ADA2`)
- Soft ember/honey/sage priority badges matching the cozy palette
- Zero pure white cards.

### AC-003 — Harmonized Search & Segment Control
Given Cozy Night mode is active
When viewing `TasksView`
Then the search textfield and `TaskDateSegmentBar` display warm wood backgrounds and terracotta active pills instead of white boxes.

### AC-004 — Automated Test Verification
Given `ProductivityOSTests`
When running tests
Then all unit tests pass with zero regression.

## Change History
- Initial Approved spec for vibrant cozy night palette and task list styling.
