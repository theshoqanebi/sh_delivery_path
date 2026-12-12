# sh_delivery_path

A Flutter widget that renders a delivery route: a list of stops, each with its
own progress, drawn as colored markers joined by a connecting line.

![The example app, tracking a parcel in English, Arabic, and dark theme](screenshots/example.png)

![A delivery route in light and dark themes, and in Arabic](screenshots/route.png)

![All seven stop states, and a horizontal route](screenshots/states.png)

## Installation

```yaml
dependencies:
  sh_delivery_path: ^0.2.0
```

## Usage

```dart
import 'package:flutter/material.dart';
import 'package:sh_delivery_path/sh_delivery_path.dart';

DeliveryPath(
  locations: const [
    Location(
      name: 'Warehouse',
      description: 'Picked up 08:10',
      state: LocationState.completed,
    ),
    Location(
      name: 'Sorting hub',
      description: 'Arrived 10:45',
      state: LocationState.current,
    ),
    Location(name: 'Customer', state: LocationState.pending),
  ],
)
```

`DeliveryPath` works with only `locations`; every other property is optional.
It works in apps using either `package:flutter/material.dart` or
`package:material_ui`. The current stop defaults to the theme's primary color, completed stops to
green, and pending stops to grey.

A stop's `description` is hidden by default; tapping the row expands it, and
tapping again collapses it. A chevron marks the rows that expand; rows without a
description are not tappable.

### Customisation

| Property | Applies to | Default |
| --- | --- | --- |
| `pendingColor`, `currentColor`, `completedColor` | marker + connector color | grey / theme primary / green |
| `pendingStyle`, `currentStyle`, `completedStyle` | `Location.name` text style | inherited |
| `pendingIcon`, `currentIcon`, `completedIcon` | [HugeIcons](https://pub.dev/packages/hugeicons) icon inside the marker | coming-soon / delivered / check |
| `stateStyles` | color, text style, icon, marker radius, dashed line, glow, and label of any state | see below |
| `descriptionStyle` | `Location.description` text style | inherited, in the theme's muted text color |
| `nameMaxLines` | lines before a name is cut off | no limit |
| `iconColor`, `iconSize` | the icon inside every marker | black or white, whichever contrasts / 24 |
| `markerShape` | outline of every marker | rounded square |
| `connectorWidth`, `markerGap`, `stopPadding` | line width and spacing | 2 / 12 / 16 |
| `axis`, `horizontalExtent` | direction, and stop width when horizontal | vertical / 120 |
| `scrollable`, `controller`, `padding` | scrolling | off / none / zero |

Icons come from the `hugeicons` package. To pass your own, add it to your app
(`flutter pub add hugeicons`) and import `package:hugeicons/hugeicons.dart`.

#### States

Besides `pending`, `current`, and `completed`, a stop can be `failed`,
`delayed`, `cancelled`, or `returned`. Restyle any of them with `stateStyles`:

```dart
DeliveryPath(
  locations: stops,
  stateStyles: const {
    LocationState.pending: LocationStateStyle(dashed: true),
    LocationState.failed: LocationStateStyle(
      color: Colors.deepOrange,
      label: 'Not delivered',
    ),
  },
)
```

Set `glow: true` to draw attention to a state with a soft, pulsing halo, for
example around the current stop:

```dart
stateStyles: const {
  LocationState.current: LocationStateStyle(glow: true),
},
```

The halo holds still when the system asks for reduced motion. It never finishes
animating, so use `pump` rather than `pumpAndSettle` in widget tests.

Screen readers announce the `label`. The defaults are in English and Arabic,
following the app's locale; set `label` for other languages.

#### Taps and custom content

```dart
DeliveryPath(
  locations: stops,
  onLocationTap: (location) => showOnMap(location),
  onExpansionChanged: (location, expanded) => log(location, expanded),
  trailingBuilder: (context, location) =>
      location.state == LocationState.completed ? const Text('08:10') : null,
  iconBuilder: (context, location) =>
      location.id == 'home' ? const Icon(Icons.home) : null,
)
```

Set `Location.initiallyExpanded` to open a stop from the start. If the list can
change, give each stop a unique `Location.id` so that an open description stays
with its stop.

#### Long and horizontal routes

`DeliveryPath` builds every stop and takes the space it needs. Set
`scrollable: true` to make it scroll by itself and build stops only as they come
into view; it then needs a bounded size, like a `ListView`.

```dart
SizedBox(
  height: 160,
  child: DeliveryPath(
    locations: stops,
    axis: Axis.horizontal,
    scrollable: true,
  ),
)
```

#### Per-stop icons

A single stop can override the icon for its state with `Location.icon`:

```dart
DeliveryPath(
  locations: const [
    Location(
      name: 'Warehouse',
      state: LocationState.completed,
      icon: HugeIcons.strokeRoundedWarehouse,
    ),
    Location(
      name: 'Customer',
      state: LocationState.pending,
      icon: HugeIcons.strokeRoundedHome01,
    ),
  ],
)
```

#### Marker radius

`Location.markerRadius` sets the corner radius of one stop's marker: `0` is a
square, and half the marker's size or more is a circle.

```dart
DeliveryPath(
  locations: const [
    Location(
      name: 'Warehouse',
      state: LocationState.completed,
      markerRadius: 0,
    ),
    Location(
      name: 'Customer',
      state: LocationState.pending,
      markerRadius: 16,
    ),
  ],
)
```

Use `LocationStateStyle.markerRadius` for every stop in a state, or
`markerShape` for the whole route. The most specific one wins.

`LocationWidget`, the single-row building block, is also exported for custom
layouts; pass `initiallyExpanded: true` to start with its description open.

The widget respects `Directionality`, so wrapping it in
`Directionality(textDirection: TextDirection.rtl, ...)` mirrors the layout.

## Example

The app in the first screenshot lives in [`example/`](example/). It tracks a
parcel from Baghdad to Basra, with a status picker, Arabic, and a dark theme.

![The example app on a desktop, with the map beside the route](screenshots/example_desktop.png)

Run it with:

```sh
cd example
flutter run
```
