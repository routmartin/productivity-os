# iOS Schedule Shift Hierarchy & 12-Hour Time Format Specification

## Status
Approved

## Problem Statement
Based on user evaluation of the iOS Daily Schedule Link-Map screen:
1. **Ambiguous Master-Child Relationship**:
   - The Shift Header (`ScheduleShiftHeaderView`) and the child nodes inside each shift (`ScheduleHabitNodeView`, `ScheduleActivityNodeView`, `ScheduleRechargeNodeView`, `ScheduleAnchorNodeView`) are rendered as flat, disconnected items in a loose vertical list.
   - The shift header is styled as floating text on the canvas while child nodes are styled as full-width rounded cards. This inverts the visual hierarchy: the child items appear more prominent than the parent shift header.
   - Users cannot visually identify which steps belong to which shift without reading the text carefully.
2. **24-Hour Time Formatting Friction**:
   - Schedule times and phase windows are currently rendered in raw 24-hour military time (e.g. `06:20 – 10:00`, `14:00`, `23:20`).
   - The user requested 12-hour format with AM/PM indicators (e.g. `6:20 AM – 10:00 AM`, `2:00 PM`, `11:20 PM`) to match mobile circadian ergonomics.

---

## Acceptance Criteria

### AC-001: 12-Hour Time Formatter Engine
- A dedicated utility `ScheduleTimeFormatter` converts 24-hour time strings (`"HH:mm"` or `"H:mm"`) into 12-hour format:
  - `"06:20"` -> `"6:20 AM"`
  - `"09:00"` -> `"9:00 AM"`
  - `"12:00"` -> `"12:00 PM"`
  - `"13:00"` -> `"1:00 PM"`
  - `"23:20"` -> `"11:20 PM"`
  - `"00:00"` -> `"12:00 AM"`
- Converts time ranges:
  - `"06:20 – 10:00"` -> `"6:20 AM – 10:00 AM"`
  - `"10:00 – 12:00"` -> `"10:00 AM – 12:00 PM"`
  - `"12:00 – 18:30"` -> `"12:00 PM – 6:30 PM"`
  - `"20:00 – 23:20"` -> `"8:00 PM – 11:20 PM"`
- Supports multiple separators (`–`, `—`, `-`) and safely preserves already-formatted strings or invalid inputs.

### AC-002: Shift Header (Master) Card & Visual Anchor
- In `ScheduleShiftHeaderView`:
  - Renders as a styled Master Section Header card with circadian theme background tint (`theme.background`), border (`theme.border`), and rounded corners.
  - The kicker displays the 12-hour formatted time range:
    - e.g. `SHIFT 01 · 6:20 AM – 10:00 AM` or `DEEP FOCUS · 10:00 AM – 12:00 PM`.
  - Prominently showcases Shift Title, Subtitle, Completion Progress Badge (`2/5 completed`), and the `+ Add Step` action button.

### AC-003: Master-Child Indented Section Container & Vertical Guide Rail
- In `ScheduleJourneyLayoutView` and `deepWorkSection`:
  - Each shift forms a distinct Section.
  - Child steps are indented on the leading side (`padding(.leading, 18)`) and connected to the Master Header by a vertical guide rail / timeline branch in `theme.accent.opacity(0.35)`.
  - Connector nodes (circadian dots) link the rail directly into each child step.
  - Empty state inside a shift displays a dedicated indented placeholder.

### AC-004: Universal 12-Hour Time Display in Schedule Nodes & Sheets
- `ScheduleActivityNodeView`: Displays 12-hour time in normal and active focus states.
- `ScheduleHabitNodeView`: Displays 12-hour time in habit time pills.
- `ScheduleAnchorNodeView`: Displays 12-hour time for wake, bedtime target, and projected overflow.
- `ScheduleRechargeNodeView`: Displays 12-hour time in recovery pills.
- `ScheduleBedtimeBanner`: Displays 12-hour target and projected bedtime.
- `ScheduleNodeDetailSheet`: Displays 12-hour start and end times in hero time card and metadata.

### AC-005: Comprehensive Unit Tests & Zero Regressions
- Unit test suite `ScheduleTimeFormatterTests` tests all 12-hour conversion scenarios.
- Updated `ScheduleShiftHeaderTests` validates 12-hour kicker formatting.
- All existing iOS unit tests pass with zero failures.
