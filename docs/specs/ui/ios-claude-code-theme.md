# iOS Claude Code Theme

## Status
Approved

## Problem
The previous dark modes leaned heavily toward either an overly dark pitch-black void or an earthy cabin-wood brown, neither of which felt clean, modern, or inspiring for focused development and planning. The user requested adopting the signature **Claude Code** aesthetic: a sophisticated warm-charcoal stone background, Anthropic Cream typography, and the iconic Claude Burnt Orange / Terracotta accent (`#D97757`).

## Goal
1. **Claude Code Palette Calibration**: Transform the dark appearance across the iOS app into the authentic Claude Code developer aesthetic.
2. **Warm Charcoal Surfaces**: Replace brownish wood tones with sleek warm neutral dark stone (`#1A1A18` canvas, `#262624` cards, `#32322E` elevated chips, `#383834` borders).
3. **Anthropic Cream & Terracotta Typography**: Use Anthropic Cream (`#FAF9F5`) for primary text and Claude Burnt Orange (`#D97757`) for active indicators, primary CTAs, and status highlights.
4. **Cohesive Terminal-Grade Minimalism**: Apply this theme across `TasksView`, `TaskRowView`, `TimeAnchorCardView`, `Focus` screens, and `MiniFocusBarView`.

## Color Token Mapping

| Role | Hex | Name / Reference |
| :--- | :--- | :--- |
| Canvas Background | `#1A1A18` | Claude Base Charcoal |
| Card Surface | `#262624` | Claude Dark Stone Surface |
| Elevated Surface / Pill | `#32322E` | Claude Elevated Chip |
| Border Rim | `#383834` | Claude Subtle Stone Rim |
| Primary Text | `#FAF9F5` | Anthropic Cream (High Contrast) |
| Secondary Text | `#A39E93` | Claude Muted Stone |
| Tertiary Text | `#6E6A62` | Claude Subdued Stone |
| Primary Accent | `#D97757` | Claude Signature Burnt Orange / Terracotta |
| Accent Secondary | `#BF5B3B` | Deep Burnt Orange Gradient Stop |
| Warning / Amber | `#E8C47C` | Claude Warm Amber |
| Success / Green | `#7EC699` | Claude Soft Muted Green |

## Acceptance Criteria

### AC-001 — Claude Code Palette Precision
Given the user activates dark appearance (or selects "Cozy Night / Claude" theme)
When viewing any screen in the app
Then surfaces render using Claude Base Charcoal (`#1A1A18`) and Dark Stone (`#262624`) with Anthropic Burnt Orange (`#D97757`) accents and Anthropic Cream text (`#FAF9F5`).

### AC-002 — Sleek TaskRowView & Task List
Given dark appearance is active
When viewing `TasksView`
Then:
- Task cards render in `#262624` with crisp 1px `#383834` borders
- Task titles render in Anthropic Cream (`#FAF9F5`)
- Icon container uses `#D97757` with 0.15 opacity background and `#D97757` icon
- Priority badges match Claude syntax colors (Soft Red `#F4845F`, Warm Amber `#E8C47C`, Soft Green `#7EC699`)
- Search bar and segment bar use `#262624` and `#32322E` with `#D97757` active indicators.

### AC-003 — TimeAnchorCardView Claude Styling
Given dark appearance is active
When viewing `TimeAnchorCardView` on the Today tab
Then:
- Background is `#262624` with `#383834` border
- Clock digits render in `#FAF9F5` Anthropic Cream
- Radial ambient lamp glow uses `#D97757` at 0.12 opacity
- CTA button uses Claude Burnt Orange gradient (`#D97757` $\rightarrow$ `#BF5B3B`).

### AC-004 — Focus Screens Continuity
Given dark appearance is active
When viewing Focus execution screens (`FocusPreparationView`, `ActiveFocusView`, `FocusCompletionView`, `MiniFocusBarView`)
Then all backgrounds, cards, countdown clocks, and control buttons align with the Claude Code charcoal and burnt orange palette.

### AC-005 — Automated Test Verification
Given `ProductivityOSTests`
When running tests
Then all test suites pass with zero regressions.

## Change History
- Initial Proposed spec for Claude Code theme transformation.
