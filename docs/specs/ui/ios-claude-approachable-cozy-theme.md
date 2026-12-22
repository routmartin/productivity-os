# iOS Claude Approachable Cozy Theme

## Status
Approved

## Problem
Currently, the light mode of Productivity OS iOS (`apps/ios`) uses a legacy palette centered around cold electric purple (`#6C47FF`) and lavender canvas surfaces (`#F8F7FC`, `#F0EEF8`). While dark mode was successfully unified under the **Claude Code** aesthetic (`#1A1A18` warm charcoal and `#D97757` burnt orange), the daytime experience feels clinical and disconnected from the physical warmth of the product vision.

The user has provided a verified Figma redesign concept: **"Claude redesign concept - Approachable Intelligence" (node-id: 1-518)**. This design embodies humanistic, approachable intelligence through warm parchment oatmeal canvas, light warm ivory surfaces, warm taupe/stone inputs, vibrant terracotta brand accents, and high-contrast warm near-black charcoal typography. The "Cozy" theme needs to be redesigned to faithfully match this Figma reference across all iOS screens and components.

## Goal
1. **Calibrate Claude Approachable Cozy Light Foundation Tokens**: Update foundation tokens in `AppColors.swift` so that light appearance renders with Claude Warm Linen canvas (`#E6DFDA`), light ivory elevated surfaces (`#EDE9E5`), subtle stone rims (`#D0CBC9` / `#DDD6D0`), and vibrant terracotta brand accents (`#EC8754`).
2. **Warm Charcoal Typography & Soft Grays**: Replace deep navy and purple text tokens with warm near-black charcoal (`#1D1B1A`), muted graphite subtitles (`#686868` / `#7C7875`), and subdued sand gray placeholders (`#9B9692`).
3. **Approachable Priority Badge System**: Replace cold pastel badges with warm terracotta high-priority badges (`#EC8754` text on `#FBECE5`), amber medium-priority badges (`#D9822B` text on `#FEF3C7`), and sage green low-priority badges (`#608558` text on `#E8EFE5`).
4. **AppTheme Integration**: Ensure seamless appearance switching and persistence across Light/Cozy, Cozy Night (Claude Code), and System modes in `AppTheme.swift`.
5. **Component Harmonization**: Update component styling in `TasksView`, `TaskRowView`, `TaskDateSegmentBar`, `ScheduleView`, `GoalsView`, and the Mooas desk flip clock (`MooasFlipClockView` and `TimeAnchorCardView`) to deliver an authentic, tactile desk experience.
6. **Zero Dark Mode Regressions**: Preserve 100% of the verified Claude Code dark mode behavior when dark appearance is selected.

## User Story
As an iOS user:
- I want Productivity OS to feel tactile, warm, and approachable during the day, like a clean linen notepad with subtle terracotta accents.
- I want high-contrast charcoal typography and warm stone input fields that reduce eye strain without feeling stark white or cold purple.
- I want priority pills that communicate urgency naturally through warm terracotta, amber, and sage tones.
- I want a cohesive desk aesthetic whether I am reviewing tasks, planning my circadian schedule, or running a focused work session with the Mooas split-flap clock.

## Color Token Mapping Table

The tokens below are extracted directly from the user's design reference swatches:
- `#C15F3C` (RGB 193, 95, 60): Primary Terracotta Accent
- `#FFFFFF` (RGB 255, 255, 255): Card / High Contrast Surface
- `#F4F3EE` (RGB 244, 243, 238): Warm Parchment Base Canvas
- `#B1ADA1` (RGB 177, 173, 161): Warm Stone / Border Rim & Secondary Surface
- `#141413` (Anthropic Near-Black): Primary Text

| Role / Semantic Token | Figma Hex | Token Name in Design System | Description / Reference |
| :--- | :--- | :--- | :--- |
| **Canvas Base** | `#E6DFDA` | `cozyCanvasLight` / `canvas` (Light) | Claude Warm Linen / Parchment Oatmeal base background |
| **Elevated Surface / Card** | `#EDE9E5` | `cozySurfaceLight` / `surface` (Light) | Light Warm Ivory Cream for cards, containers, and rows |
| **High Contrast Card** | `#FAF8F5` / `#FFFFFF` | `cozySurfaceHighContrast` | Clean high-contrast card surface for focal content |
| **Secondary Surface / Input** | `#DFD9D4` / `#BFB8B4` | `cozySurfaceSecondary` / `canvasSecondary` (Light) | Warm Stone / Taupe for search bars, text fields, chips |
| **Border / Stroke Rim** | `#D0CBC9` / `#DDD6D0` | `cozyBorderLight` / `surfaceBorder` (Light) | Subtle warm stone rim for card strokes and dividers |
| **Primary Brand Accent** | `#EC8754` | `cozyAccent` / `primary` (Light) | Claude Vibrant Terracotta / Coral-Apricot Asterisk Logo |
| **Accent Pressed / Active** | `#D97757` | `cozyAccentDark` / `primaryDark` (Light) | Deeper terracotta for active/pressed button states |
| **Accent Deep Gradient Stop** | `#BF5B3B` | `cozyAccentDeep` | Deep terracotta gradient stop for hero CTAs |
| **Accent Subtle Tint** | `#FBECE5` / `#FDF1EA` | `cozyAccentTint` / `primaryTint` (Light) | Soft terracotta wash for badge backgrounds and active pills |
| **Text Primary** | `#1D1B1A` | `cozyTextPrimary` / `textPrimary` (Light) | Warm Near-Black Charcoal for body text and bold headers |
| **Text Secondary** | `#686868` / `#7C7875` | `cozyTextSecondary` / `textSecondary` (Light) | Muted Graphite for captions, subtitles, and timestamps |
| **Text Tertiary / Placeholder** | `#9B9692` / `#A6A19E` | `cozyTextTertiary` / `textTertiary` (Light) | Subdued Sand Gray for placeholder text and secondary icons |
| **Priority High Text** | `#EC8754` | `priorityHighText` (Light) | Vibrant terracotta text |
| **Priority High Background** | `#FBECE5` | `priorityHighBackground` (Light) | Warm terracotta wash |
| **Priority Medium Text** | `#D9822B` | `priorityMediumText` (Light) | Warm amber text |
| **Priority Medium Background** | `#FEF3C7` | `priorityMediumBackground` (Light) | Soft warm cream amber wash |
| **Priority Low Text** | `#608558` | `priorityLowText` (Light) | Claude approachable sage olive green text |
| **Priority Low Background** | `#E8EFE5` | `priorityLowBackground` (Light) | Soft sage wash |
| **Success State** | `#2E7D32` / `#1E9E6A` | `success` (Light) | Calibrated natural green for completed tasks |
| **Warning / Caution** | `#D9822B` | `warning` (Light) | Approachable amber for shift alerts and warnings |

## Architecture: Unified Claude Day & Night Token Engine

```mermaid
flowchart TD
    ThemePref["AppTheme Preference (.light / .cozyNight / .system)"] --> RootColorScheme["SwiftUI .preferredColorScheme()"]
    RootColorScheme --> DynamicEngine["Color.dynamic(light:dark:)"]

    subgraph LightDay["Claude Approachable Cozy (Day / Light Mode)"]
        CanvasLight["Canvas Base: #F4F3EE (Warm Parchment)"]
        SurfaceLight["Card Surface: #FFFFFF (Pure White)"]
        InputLight["Input / Secondary: #EBE9E1 (Warm Stone)"]
        BorderLight["Border Rim: #B1ADA1 @ 35% (Stone Rim)"]
        AccentLight["Accent: #C15F3C (Claude Terracotta)"]
        TextLight["Text Primary: #141413 (Anthropic Charcoal)"]
    end

    subgraph DarkNight["Claude Approachable Cozy (Night / Dark Mode)"]
        CanvasDark["Canvas Base: #141413 (Anthropic Charcoal)"]
        SurfaceDark["Card Surface: #1F1E1D (Warm Dark Stone)"]
        InputDark["Input / Secondary: #2B2A27 (Elevated Chip)"]
        BorderDark["Border Rim: #383834 (Subtle Stone Rim)"]
        AccentDark["Accent: #C15F3C (Claude Terracotta)"]
        TextDark["Text Primary: #F4F3EE (Parchment Cream)"]
    end

    DynamicEngine --> AppColorsTokens["AppColors Semantic API (canvas, surface, primary, textPrimary, etc.)"]
    LightDay -.-> DynamicEngine
    DarkNight -.-> DynamicEngine
    AppColorsTokens --> TasksTab["Tasks Tab & Priority Pills"]
    AppColorsTokens --> ScheduleTab["Schedule Tab & Circadian Shifts"]
    AppColorsTokens --> GoalsTab["Goals & Projects"]
    AppColorsTokens --> FlipClock["Mooas Split-Flap Focus Clock"]
```

## Rules
1. **Parchment Linen Canvas**: In light/cozy mode, the root canvas must render using Claude Warm Linen (`#E6DFDA`). Pure white canvas (`#FFFFFF`) or lavender (`#F8F7FC`) backgrounds are strictly prohibited.
2. **Elevated Warm Surfaces**: Card surfaces, rows, and modal sheets must render using `#EDE9E5` or `#FAF8F5`, bordered by subtle warm stone rims (`#D0CBC9` / `#DDD6D0`).
3. **Terracotta Accent Primacy**: The primary brand color in light mode is vibrant terracotta (`#EC8754`), backed by a warm gradient (`#EC8754` $\rightarrow$ `#D97757`) for hero buttons and a delicate wash (`#FBECE5`) for active pills and selection chips.
4. **Warm Near-Black Typography**: Primary typography must use `#1D1B1A` instead of stark black (`#000000`) or cool navy (`#111026`), delivering optimum readability on parchment surfaces.
5. **No Regressions in Dark Mode**: All dark mode tokens (`#1A1A18`, `#262624`, `#FAF9F5`, `#D97757`) and circadian shift calibrations established in Spec `ios-claude-code-theme-full-app.md` must remain completely intact.
6. **Dynamic Theme Switching**: Theme changes via `AppTheme` must resolve immediately without requiring an app relaunch.

## Acceptance Criteria

### AC-001 — Claude Approachable Cozy Foundation Tokens
Given the user is in Light appearance (or selects the Cozy Light theme)
When inspecting foundation tokens in `AppColors`:
Then:
- `AppColors.canvas` resolves to `#E6DFDA` (Warm Linen / Parchment Oatmeal).
- `AppColors.surface` resolves to `#EDE9E5` (Light Warm Ivory Cream) or `#FAF8F5`.
- `AppColors.canvasSecondary` resolves to `#DFD9D4` (Warm Stone / Taupe).
- `AppColors.surfaceBorder` resolves to `#D0CBC9` (Subtle Warm Stone Rim).
- `AppColors.primary` resolves to `#EC8754` (Claude Vibrant Terracotta).
- `AppColors.primaryDark` resolves to `#D97757`.
- `AppColors.primaryTint` resolves to `#FBECE5` (Warm Terracotta Wash).
- `AppColors.primaryGradient` resolves from `#EC8754` to `#D97757`.
- `AppColors.textPrimary` resolves to `#1D1B1A` (Warm Near-Black Charcoal).
- `AppColors.textSecondary` resolves to `#686868` (Muted Graphite).
- `AppColors.textTertiary` resolves to `#9B9692` (Subdued Sand Gray).
- Priority badge tokens resolve to:
  - High: Text `#EC8754`, Background `#FBECE5`
  - Medium: Text `#D9822B`, Background `#FEF3C7`
  - Low: Text `#608558`, Background `#E8EFE5`

### AC-002 — AppTheme Integration & Appearance Selection
Given the user navigates to the "Me" (Profile) tab and selects Appearance
When selecting the theme options:
Then:
- The theme preference persists in `UserDefaults` under key `AppTheme.storageKey` (`"app_theme_preference"`).
- The theme options correspond to `.light` (Cozy Light), `.cozyNight` (Claude Code Dark), and `.system`.
- In `.light` mode, the app applies `.light` color scheme and renders the Claude Approachable Cozy tokens.
- In `.cozyNight` mode, the app applies `.dark` color scheme and renders the Claude Code Dark Charcoal tokens.
- In `.system` mode, SwiftUI inherits from iOS system settings (`nil` colorScheme).

### AC-003 — Tasks Tab & Component Styling
Given light/cozy appearance is active
When viewing `TasksView` and its subcomponents:
Then:
- The screen canvas background is `#E6DFDA`.
- Search field container renders with `#DFD9D4` background and `#D0CBC9` border.
- Segmented filter bar (`TaskDateSegmentBar`) renders on `#DFD9D4` track with `#EDE9E5` selection pill and `#1D1B1A` active text.
- Task rows (`TaskRowView`) render with `#EDE9E5` card surface, `#D0CBC9` stroke, `#1D1B1A` task title, and `#686868` subtitle.
- Task icon circular container uses `#FBECE5` background with `#EC8754` icon foreground.
- Priority badges match the calibrated warm palette (High: `#EC8754` on `#FBECE5`, Med: `#D9822B` on `#FEF3C7`, Low: `#608558` on `#E8EFE5`).

### AC-004 — Schedule, Goals & Mooas Flip Clock Continuity
Given light/cozy appearance is active
When viewing the Schedule tab, Goals tab, and Mooas desk instruments:
Then:
- `ScheduleView` canvas renders in `#E6DFDA`, with circadian shift cards adopting warm ivory backgrounds and warm stone borders.
- `GoalsView` cards and progress rings adopt warm ivory surfaces (`#EDE9E5`) with terracotta progress indicators (`#EC8754`).
- `TimeAnchorCardView` on the Today tab renders with `#EDE9E5` card background, `#D0CBC9` border rim, warm charcoal clock digits (`#1D1B1A`), and hero CTA in `#EC8754` gradient.
- `MooasFlipClockView` in `.naturalBeech` theme renders:
  - Solid beech pedestal in natural warm oak (`#D7A878` / `#C49563`).
  - Warm matte ivory flap cards in `#FFFDF9` or `#FAF8F5` with `#D0CBC9` border rim.
  - Split-flap digits in mechanical graphite charcoal (`#1D1B1A`).
  - Minute indicator and accents in vibrant terracotta (`#EC8754`).

### AC-005 — Automated Test Verification
Given the test suite `ProductivityOSTests` in `apps/ios`
When running `swift test --package-path apps/ios`
Then:
- `AppThemeTests.swift` verifies that all dynamic foundation tokens resolve to their exact Claude Approachable Cozy hex values in light traits and Claude Code values in dark traits.
- Theme serialization, storage keys, and case counts pass with zero regressions.
- All existing 232 test cases pass without errors.

## Edge Cases
- **Dynamic System Switching at Sunset**: If `.system` is selected and the iOS operating system shifts from light to dark appearance at dusk, views must transition seamlessly from Claude Warm Linen (`#E6DFDA`) to Claude Code Charcoal (`#1A1A18`) without layout flicker or cached color artifacts.
- **Accessibility - Increase Contrast**: When iOS "Increase Contrast" is toggled on, borders (`#D0CBC9`) must remain legible against `#EDE9E5` and `#E6DFDA` surfaces.
- **Nil / Unassigned Priority**: When a task has no priority assigned (`priority == .none`), the row should render with neutral secondary text (`#686868`) and elevated chip background (`#DFD9D4`) rather than high-contrast alert colors.

## Out of Scope
- Modifying Web (`apps/web`) or Backend (`apps/api`) color systems.
- Introducing third-party theming frameworks or heavy external libraries.
- Changing dark mode tokens (Claude Code Dark is already approved and verified).

## Open Decisions
- **D1: Default Light Theme Replacement vs. Selectable Legacy Option**:
  - *Option A (Recommended)*: Redesign the standard Light mode directly so that Light mode *is* Claude Approachable Cozy. This pairs the daytime "Claude Approachable Intelligence" (`#E6DFDA` / `#EC8754`) with the nighttime "Claude Code" (`#1A1A18` / `#D97757`), completely replacing the cold electric purple legacy palette.
  - *Option B*: Retain cold electric purple as "Classic Light" and add a 4th option to `AppTheme` (`.classicLight`, `.cozyLight`, `.cozyNight`, `.system`).
- **D2: High-Contrast Card Surface Choice**:
  - Whether primary elevated cards use `#EDE9E5` (warm ivory cream) with high-contrast `#FAF8F5` inner sections, or pure `#FFFFFF` for maximum separation against `#E6DFDA`.
- **D3: Secondary Input / Search Field Hex**:
  - Whether search fields and pill tracks use `#DFD9D4` (soft warm stone, lower contrast) or `#BFB8B4` (deeper taupe stone rim).

## Change History
- **2026-11-21**: Initial Proposed specification authored for Claude Approachable Cozy Theme redesign based on Figma artboard node `1:518`.
