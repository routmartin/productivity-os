# iOS Schedule — Planner Buddy Header & Hand-Drawn Tab Menu

## Status
Approved (2026-12-21, by the product owner in chat)

## Problem
The app icon was redesigned as "Happy Planner": a hand-drawn calendar character with thick ink outlines.
The Schedule screen does not carry any of that identity, so the icon and the first screen feel unrelated.

## Goal
Bring the hand-drawn identity into the Schedule screen chrome only:
1. The Routine / Deep Work tab menu uses an ink-outlined, hand-drawn style.
2. The screen header shows the planner buddy character next to an ink-outlined `+` button.

## Scope
In scope: `ScheduleView.headerSection`, `ScheduleView.scheduleTabBar`, a new `SchedulePlannerBuddyView`,
and the bottom tab bar icons in `MainTabView` / `AppTab` (AC-007).

Out of scope (must remain visually unchanged): the Daily Link-Map itself — phase / shift header cards,
step (node) cards, time pills, guide rails, the Deep Work empty state, and all sheets.

## Design Reference
Design canvas "Happy Planner — iOS App Icon", artboards "Schedule restyle — Routine (proposal)" and
"Schedule restyle — Deep Work empty (proposal)". Only the header and tab menu from those mockups apply;
the progress strip and the Deep Work empty-state illustration shown there are NOT part of this spec.

## Acceptance Criteria

### AC-001: Hand-Drawn Tab Menu
- **Given** the Schedule screen
- **Then** the Routine / Deep Work menu container has a 2pt ink outline (`AppColors.textPrimary`) and 14pt corner radius
- **And** the selected segment is a `AppColors.surface` pill with a 2pt ink outline and a solid 2pt x 2pt offset ink shadow
- **And** the selected label stays `AppColors.primary`, unselected labels stay `AppColors.textSecondary`
- **And** switching segments keeps the existing `matchedGeometryEffect` spring animation and `isSelected` accessibility trait.

### AC-002: Planner Buddy in Header
- **Given** the Schedule screen header
- **Then** the date, title and subtitle remain as specified in `ios-schedule-deep-work-tab-spec.md`
- **And** the planner buddy character (vector, `SchedulePlannerBuddyView`) is shown between the text block and the `+` button
- **And** the buddy is decorative for VoiceOver except for its mood label (e.g. "Planner buddy, all steps done").

### AC-003: Buddy Mood Reflects Today's Progress
- **Given** the steps of the selected tab (Routine: every non-`deepFocus` phase; Deep Work: `deepFocus`), excluding `anchor` nodes
- **When** there are no such steps **Then** the mood is `.sleepy` (closed eyes, "z z")
- **When** every such step is completed **Then** the mood is `.proud` (check badge and burst lines)
- **Otherwise** the mood is `.happy`.

### AC-004: Hand-Drawn `+` Button
- **Given** the header `+` button
- **Then** it is a 44pt `AppColors.primary` circle with a 2pt ink outline and a solid 3pt x 3pt offset ink shadow
- **And** it keeps its behaviour (opens Add Step for the selected tab) and has the accessibility label "Add step".

### AC-005: Dark Mode
- Outlines and offset shadows use `AppColors.textPrimary`, so they turn light in dark mode.
- The buddy keeps its own fixed illustration colours (white page, near-black ink, clay cheeks).

### AC-007: Hand-Drawn Bottom Tab Bar Icons *(added 2026-12-21)*
- **Given** the main bottom tab bar (`MainTabView`, iOS 26 Liquid Glass `TabView`)
- **Then** Schedule, Goals, Tasks and Me use hand-drawn template icons from `Assets.xcassets`
  (`tab-schedule`, `tab-goals`, `tab-tasks`, `tab-me`) via `AppTab.assetName`, instead of SF Symbols
- **And** the Schedule icon is the planner buddy's calendar face
- **And** the selected tab is tinted `AppColors.primary`
- **And** the bar itself stays the system Liquid Glass bar (no custom outline or shadow is possible there).

### AC-006: Tests
- `SchedulePlannerBuddyTests` covers AC-003 for both tabs (empty, partial, all done, anchors ignored).
- `AppTabTests.testAppTabHandDrawnAssetNames` covers AC-007 asset names.
