# ADR: Arknights-style theme on Material color roles

**Status:** Accepted
**Date:** 2026-12-24 (recorded; introduced on 2026-11-24, moved to `ThemeData` on 2026-12-07)

## Context

The task and reward screens follow the mission screens of the game Arknights: flat angular panels, dark navigation blocks, a blue accent, reward cards with status stamps. The first version kept its colors in a separate class, `ArkPalette`, next to the Material theme. Colors were defined in two places, and Material widgets (dialogs, menus, text fields) did not match the Ark widgets.

## Decision

- The theme is a pair of fixed `ColorScheme`s, light and dark, in `ApplicationTheme`. `buildThemeData` derives the Material component themes from them: corners of 2 px, buttons with a cut corner (`arkCutShape`), flat cards and underlined text fields.
- `ArkPalette` is removed. Every widget, Ark or Material, takes its colors from `Theme.of(context).colorScheme`.
- The Ark widgets live in `packages/ui/lib/src/widget/ark` and depend on neither features nor translations.
- The user chooses only the theme mode (system, light, dark), not the colors.

## Consequences

- A color is changed in one place and applies to Ark and Material widgets in both modes.
- The Ark widgets use Material color roles, so a role has to fit both: for example `secondary` is the dark color of the navigation blocks and the application bar.
- Another color theme needs only another pair of color schemes; the widgets stay the same.
- Dialogs use the frame `ArkDialog`; only the developer dialogs and the system pickers keep the Material layout with the theme colors.
- The font is Oswald, bundled in `packages/ui` under the SIL Open Font License: narrow, angular and with Cyrillic. Rajdhani is closer to the game but has no Cyrillic. It is set in one place, `arkFontFamily`; descriptions and entered text keep the system font, which reads better in small sizes.
- The style is an imitation. No assets of the game are included; this has to stay so for publishing in stores.
