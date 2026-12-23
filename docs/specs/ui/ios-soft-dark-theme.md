# iOS Soft Dark Theme

## Status
Approved (in chat, 2026-12-23)

## Problem
The dark appearance is uncomfortable to look at: near-white text on a
near-black canvas (16.6:1) glares, while several coloured labels are hard to
read (Bedtime shift label 2.0:1).

## Goal
A softer dark appearance that is comfortable to read and still looks like the
same app as the light theme.

## Behavior

### Cozy Night on iOS: evening paper *(amended)*
- The light theme drawn on warm, dimmed paper: dark text, cream cards, the
  same layout and hue families. Secondary, tertiary, accent and shift-label
  text use darker shades so they stay readable on the dimmed background.
- This applies to the Cozy Night choice and to Automatic between 7 PM and 7 AM.
- Pop-up forms and list rows use the app's surfaces, never system white.

### Dark appearance (System theme in iOS dark mode, and macOS)
- Canvas and surfaces are warm charcoal, lifted from near-black.
- Text is a dimmed warm off-white.
- Accent and shift colours keep the light theme's hue families, in lighter,
  softer shades for text and icons.
- Solid fills behind white content use a deeper terracotta.

| Role | Dark value |
| --- | --- |
| Canvas / surface / elevated / border | `1C1B19` / `262523` / `32302D` / `3A3835` |
| Text primary / secondary / tertiary | `E6E3DA` / `B4B0A5` / `928E83` |
| Accent text / accent fill | `DD8A68` / `B5593A` |
| Morning text / background | `E8955F` / `322820` |
| Afternoon text / background | `73B4D6` / `212C33` |
| Bedtime text / background | `A3A6E8` / `292836` |
| Deep focus text / background | `C09BE0` / `2E2735` |

## Acceptance Criteria

### AC-001
Given the dark appearance
When primary text is drawn on the canvas or a surface
Then its contrast is at least 7:1 and at most 14:1.

### AC-002
Given the dark appearance
When secondary, tertiary, accent or shift-label text is drawn on its background
Then its contrast is at least 4.5:1.

### AC-003
Given the dark appearance
When white content is drawn on an accent fill
Then its contrast is at least 4.5:1.

### AC-004
Given the light appearance
When any screen is shown
Then its colours are unchanged.

### AC-005
Given Cozy Night on iOS
When a light surface is drawn
Then it is a dimmed, warm cream rather than white.

### AC-006
Given Cozy Night on iOS
When primary, secondary, tertiary, accent or shift-label text is drawn on its background
Then its contrast is at least 4.5:1.

## Out of Scope
Live Activity widget colours, the web app, layout changes, the system tab bar
material.

## Change History
- 2026-12-23: Created and approved.
- 2026-12-23: Cozy Night on iOS changed from the soft dark appearance to
  evening paper (AC-005, AC-006 added). The soft dark colours were still hard
  to read and focus on. AC-001 to AC-003 now cover the dark appearance only.
- 2026-12-23: Fixed system white showing in the request log list and the
  add step, edit step and edit task forms (AC-005).
