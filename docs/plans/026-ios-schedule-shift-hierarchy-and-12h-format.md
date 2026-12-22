# Plan 026: iOS Schedule Shift Master-Child Hierarchy & 12-Hour Format

## Status
Approved

---

## 1. Specification Reference

### Primary Behavioral Source of Truth
- [docs/specs/ui/ios-schedule-shift-section-ui.md](file:///Users/metamartin/Documents/RoutMartin/productivity-os/docs/specs/ui/ios-schedule-shift-section-ui.md) (Approved)
- [docs/specs/planning/daily-schedule-linkmap.md](file:///Users/metamartin/Documents/RoutMartin/productivity-os/docs/specs/planning/daily-schedule-linkmap.md) (Approved)

### Acceptance Criteria in Scope
- **AC-001:** 12-Hour Time Formatter Engine (`ScheduleTimeFormatter`)
- **AC-002:** Shift Header (Master) Card & Visual Anchor
- **AC-003:** Master-Child Indented Section Container & Vertical Guide Rail
- **AC-004:** Universal 12-Hour Time Display in Schedule Nodes & Sheets
- **AC-005:** Comprehensive Unit Tests & Zero Regressions

---

## 2. Architectural Decisions & Product Choices

### D1: Centralized Pure Swift Time Formatter (`ScheduleTimeFormatter`)
- **Context:**
  Times arrive from API and domain models as 24-hour strings (`"06:20"`, `"10:00 – 12:00"`, `"23:20"`).
  Scattering ad-hoc `DateFormatter` instances across SwiftUI views causes performance degradation and inconsistent parsing.
- **Decision:**
  Create a thread-safe, static utility `ScheduleTimeFormatter` with cached date formatters:
  - `formatTo12Hour(_ raw: String?) -> String`
  - `formatTimeRangeTo12Hour(_ raw: String?) -> String`
  - Handles 24h to 12h conversion (e.g. `06:20` -> `6:20 AM`, `14:00` -> `2:00 PM`, `00:00` -> `12:00 AM`).
  - Gracefully preserves unparseable strings or already formatted strings.

### D2: Master-Child Hierarchy: Header Card + Indented Branch Rail
- **Context:**
  Currently, `ScheduleShiftHeaderView` is unboxed, unbordered text, while child nodes are full-width cards. This makes child cards look visually superior to the parent shift header.
- **Decision:**
  1. **Shift Header (Master)**: Encase `ScheduleShiftHeaderView` in an elevated circadian header card with subtle tint `theme.background`, border `theme.border`, rounded corners `AppRadius.md`, and top-level kickers with 12h time ranges.
  2. **Child Steps**: Indent child nodes on the leading edge (`padding(.leading, 18)`) with a continuous vertical guide rail (`Rectangle().fill(theme.accent.opacity(0.35))`) and circular connector dots leading into each child card.
  3. This establishes a clean, intuitive tree-like visual grammar where the Master Header clearly anchors all Child nodes.

---

## 3. Agent Delegation Matrix

| Agent | Target Slice | Owned Files / Scope | Verification Command | Dispatch Brief |
| :--- | :--- | :--- | :--- | :--- |
| `@ios-engineer` | Slice 1: Formatter & Node 12-Hour Time Formatting | `apps/ios/ProductivityOS/Core/Utilities/ScheduleTimeFormatter.swift`<br>`apps/ios/ProductivityOS/Features/Schedule/Components/ScheduleShiftHeaderView.swift`<br>`apps/ios/ProductivityOS/Features/Schedule/Components/Nodes/*.swift`<br>`apps/ios/ProductivityOS/Features/Schedule/Components/ScheduleBedtimeBanner.swift`<br>`apps/ios/ProductivityOS/Features/Schedule/Sheets/ScheduleNodeDetailSheet.swift` | `swift test --package-path apps/ios` | Implement `ScheduleTimeFormatter`, apply 12-hour formatting to shift header kicker and all schedule node time pills |
| `@ios-engineer` | Slice 2: Master-Child Section UI & Vertical Guide Rail | `apps/ios/ProductivityOS/Features/Schedule/Layouts/ScheduleJourneyLayoutView.swift`<br>`apps/ios/ProductivityOS/Features/Schedule/ScheduleView.swift`<br>`apps/ios/ProductivityOS/Features/Schedule/Components/ScheduleShiftHeaderView.swift` | `swift test --package-path apps/ios` | Style `ScheduleShiftHeaderView` as master card; update `ScheduleJourneyLayoutView` and `deepWorkSection` with indented child rail and connectors |
| `@ios-engineer` | Slice 3: Unit Tests Parity | `apps/ios/ProductivityOSTests/ScheduleTimeFormatterTests.swift`<br>`apps/ios/ProductivityOSTests/ScheduleShiftHeaderTests.swift` | `swift test --package-path apps/ios` | Add unit tests for 12h formatter and update shift header tests |
| `@code-reviewer` | Slice 4: Independent SDD Review | Full Git Diff across `apps/ios` and `docs/` | `./scripts/agent-review.sh` | Verify compliance against spec AC-001 through AC-005 |
