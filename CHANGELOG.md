## 0.1.0

- Initial release.
- `DeliveryPath` widget rendering a vertical list of `Location` stops.
- `LocationState` enum (`pending`, `current`, `completed`).
- Per-state colors, text styles, and HugeIcons icons, with theme-aware defaults.
- Per-stop icon override via `Location.icon`, plus `iconColor` and `iconSize`.
- Optional `Location.description`, revealed under the name when the row is tapped.
- `LocationWidget` exported for custom layouts.
