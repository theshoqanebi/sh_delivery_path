# sh_delivery_path

A Flutter widget that renders a vertical delivery route: a list of stops, each
in a **pending**, **current**, or **completed** state, drawn as colored markers
joined by a connecting line.

![The example app, tracking a parcel in English, Arabic, and dark theme](screenshots/example.png)

## Installation

```yaml
dependencies:
  sh_delivery_path: ^0.1.0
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
The current stop defaults to the theme's primary color, completed stops to
green, and pending stops to grey.

A stop's `description` is hidden by default; tapping the row expands it, and
tapping again collapses it. Rows without a description are not tappable.

### Customisation

| Property | Applies to | Default |
| --- | --- | --- |
| `pendingColor`, `currentColor`, `completedColor` | marker + connector color | grey / theme primary / green |
| `pendingStyle`, `currentStyle`, `completedStyle` | `Location.name` text style | inherited |
| `descriptionStyle` | `Location.description` text style | inherited |
| `pendingIcon`, `currentIcon`, `completedIcon` | [HugeIcons](https://pub.dev/packages/hugeicons) icon inside the marker | coming-soon / delivered / check |
| `iconColor`, `iconSize` | the icon inside every marker | white / 24 |

```dart
DeliveryPath(
  locations: stops,
  currentColor: Colors.orange,
  currentStyle: const TextStyle(fontWeight: FontWeight.bold),
  completedIcon: HugeIcons.strokeRoundedCheckmarkCircle02,
  iconSize: 20,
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
