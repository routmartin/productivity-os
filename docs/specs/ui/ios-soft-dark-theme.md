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

## Out of Scope
Live Activity widget colours, the web app, layout changes, the system tab bar
material.

## Change History
- 2026-12-23: Created and approved.
