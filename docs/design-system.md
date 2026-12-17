# Tessalytics design system

The specification is [`redesign-spec.md`](redesign-spec.md) §2: colours, type scale, spacing, motion and accessibility are defined there and nowhere else. This page only says where each part lives in the code and how to use it.

## Where it lives

| What | File |
| --- | --- |
| Colours, type roles, spacing, radii | `SharedUI/Theme/DesignTokens.swift` (`DS`, `Tone`, `TextRole`) |
| Touch feedback | `SharedUI/Theme/Haptics.swift` |
| Cards, tiles, rows, page columns | `SharedUI/Components/GlassCard.swift` |
| Buttons | `SharedUI/Components/Buttons.swift` (`.prominent`, `.quiet`) |
| Settings pages | `SharedUI/Components/SettingsPage.swift` |
| Empty, loading and error states | `SharedUI/Components/EmptyAndLoadingViews.swift` |
| Charts | `SharedUI/Charts/` |
| Maps and route pictures | `SharedUI/Maps/` |

## Rules

1. **Colour means something.** Green is charge, blue is live or driving, amber is fast charging or caution, red is a real alert. Nothing is tinted for decoration.
2. **Fill and text are different colours.** Use `Tone.fill` for marks and `Tone.text` for words. The light-mode fills do not reach 4.5:1 as text. `DesignTokenTests` computes the contrast of every pair; add a new colour there first.
3. **Colour is never the only signal.** A warning also has a symbol or says what is wrong in words.
4. **One vertical axis per chart.** Two measures of different scale become two charts, or one chart with a switch.
5. **Text sizes follow the system setting.** Use `.textRole(…)`. Side-by-side layouts use `AdaptiveRow` and `TileGrid`, which stack at accessibility sizes.
6. **Motion can be turned off.** Looping animation runs only while its page is visible, and not at all under Reduce Motion.
7. **Every string has a table entry** in all six languages. `python3 scripts/check-localizations.py` checks this.

## Navigation

Three tabs: Vehicle, Activity and Insights. Settings opens as a sheet from the gear beside the vehicle switcher. Full-screen covers are for maps only.
