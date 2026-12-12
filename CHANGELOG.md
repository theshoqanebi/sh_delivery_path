## 0.2.0

**Breaking**

- `LocationState` gained `failed`, `delayed`, `cancelled`, and `returned`;
  exhaustive `switch` statements over it need the new cases.
- `iconColor` is now nullable and defaults to black or white, whichever
  contrasts with the marker. Pass `Colors.white` for the previous look.
- `Location` has value equality, so equal stops now compare as equal.
- Long names wrap instead of being cut to one line. Pass `nameMaxLines: 1` for
  the previous look.
- Requires Flutter 3.47.2. The Dart constraint already implied this.

**Added**

- `stateStyles` to set the color, text style, icon, dashed line, and screen
  reader label of any state.
- `Location.markerRadius` and `LocationStateStyle.markerRadius` to round the
  corners of one stop's marker, or of every marker in a state.
- `LocationStateStyle.glow`, an optional halo that pulses around the marker.
- `onLocationTap`, `onExpansionChanged`, and `Location.initiallyExpanded`.
- `Location.id`, which keeps an open description with its stop when the list
  changes, and `Location.copyWith`.
- `trailingBuilder` and `iconBuilder` for custom content.
- `axis` for horizontal routes, and `scrollable` for long routes built lazily.
- `connectorWidth`, `markerGap`, `stopPadding`, `markerShape`, and `padding`.
- Screen readers announce each stop's state, in English or Arabic by default,
  and whether it is expanded.
- A chevron on stops that can be expanded.

**Fixed**

- Crash in apps using `package:material_ui` ("No Material widget found"). Apps
  using `package:flutter/material.dart` keep working.
- The connecting line breaking around stops with long or enlarged text; the
  marker now stays beside the stop's name when a description opens.
- Low contrast of the default pending and completed colors, and of icons in
  dark themes.
- The expand animation ignoring the system's reduced-motion setting.

**Changed**

- Accepts `hugeicons` 1.2 up to 4.x.
- Descriptions default to the theme's muted text color.
- Stops no longer highlight under the mouse pointer.

## 0.1.0

- Initial release.
- `DeliveryPath` widget rendering a vertical list of `Location` stops.
- `LocationState` enum (`pending`, `current`, `completed`).
- Per-state colors, text styles, and HugeIcons icons, with theme-aware defaults.
- Per-stop icon override via `Location.icon`, plus `iconColor` and `iconSize`.
- Optional `Location.description`, revealed under the name when the row is tapped.
- `LocationWidget` exported for custom layouts.
