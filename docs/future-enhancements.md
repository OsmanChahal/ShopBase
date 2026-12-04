# Future enhancements

Ideas that have been agreed on but deliberately postponed. Each entry says what
it is, why it was postponed, and what to check before building it.

## Bottom navigation bar: badges

**Status:** flagged, not built. Postponed on 2026-12-03, when the bottom bar
was moved to `crystal_navigation_bar` (`lib/widgets/app_bottom_nav.dart`).
It is meant as a separate piece of work with its own design pass.

**What it is.** A small marker on the top-right corner of a tab icon: a dot,
or a circle with a count such as "3" or "9+". It tells the user that a tab
needs attention without opening it. The bar currently shows icons only (no
labels), so badges would also carry some of the information labels would.

**Package support.** `CrystalNavigationBarItem` takes `badge: Widget?`, drawn
at `Positioned(top: 0, right: 8)` over the icon. Any widget works, e.g.
Material's `Badge`. `NavTab` in `app_bottom_nav.dart` would need a badge field
(or a badge-count callback) passed through to the item.

**Candidate badges** (data sources to verify before building):

| Tab | Badge | Possible source |
|---|---|---|
| POS | Items in the open cart | `cartItemCountProvider` (`lib/providers/cart_provider.dart`) |
| Inventory | Low-stock product count | `inventorySnapshotProvider.lowStockCount` (`lib/providers/dashboard_provider.dart`), or a per-location count from `inventory_provider.dart` |
| Dashboard | Dot when sales are unsynced or a sync was rejected | Sync queue pending/failed counts (`SyncQueueRepository`); needs a reactive provider, none exists yet |
| Customers | Probably none | n/a |

**Design notes.**
- The bar is purple glass with white icons, so a red (`AppColors.statusError`)
  or emerald (`AppColors.emeraldGreen`) circle with a thin white ring stands
  out well.
- Use at most one or two badges; more becomes noise.
- Badges must update reactively (watch providers) and hide at zero.
- Check that a "9+" badge doesn't overflow the narrowest tab on small phones.
