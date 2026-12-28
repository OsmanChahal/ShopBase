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

## Placeholders removed from app bars

**Status:** removed from the UI, not built. Recorded on 2026-12-06, during the
app bar restyle (`feature/app-bar-restyle`).

**Why removed.** These were dimmed "coming soon" controls that did nothing.
Dead controls in an app bar confuse or overwhelm users, so they were taken
out rather than left disabled. Each should come back as a normal app bar
action (`IconButton` with a tooltip) only once it really works.

| Feature | Was on | What it needs before building |
|---|---|---|
| Barcode scanner | Inventory app bar (`product_list_screen.dart`, removed in `f5da078`) | A scanner package (new dependency, needs approval); a `barcode` column on products (Supabase plus a Drift schema bump and migration); scan-to-search and scan-to-add flows |
| Help & documentation | Add Location app bar (`add_location_screen.dart`) | The help content itself, and a decision between an in-app page and a link |
| More menu (duplicate, export…) | Edit Location app bar (`edit_location_screen.dart`) | The menu actions themselves, e.g. duplicate a location or export its stock list |

**Notes.**
- `locAppBar` (`lib/widgets/location_form_widgets.dart`) no longer takes a
  `trailing` widget. Re-add that parameter when Help or the More menu is built.
- Other "coming soon" placeholders inside forms are still marked with the
  `ComingSoon` widget; search the code for `ComingSoon` to find them.

## Product roadmap (competitor gap analysis)

**Status:** agreed direction, not built. Recorded on 2026-12-08 after
benchmarking ShopBase against Loyverse, Square for Retail and Shopify POS.
The owner picks features from this list; each one still goes through its own
plan and approval.

**Scope for this phase.** A phone app only, on **iOS and Android**. Anything
that needs a second screen or a computer is in "Scale-up" below.

**Where ShopBase already leads.** USD and LBP together with the business's own
rate, sales on credit with customer balances, full offline use, WhatsApp
receipts, expenses on the dashboard, several locations with transfers and
per-location staff access at no extra cost.

### Before shipping on iPhone

- **App Store payment rules.** Apple generally requires its own in-app
  purchase for subscriptions that unlock app features. Check this before
  building the Whish Pay subscription (`subscription_screen.dart`); it may
  mean Apple in-app purchase on iPhone and Whish on Android.
- **Printers.** Many cheap Bluetooth receipt printers work only with Android
  (Bluetooth Classic). Any printer model given to shops must state iPhone
  support (Bluetooth Low Energy) as well as Android.
- **Permission texts.** iPhone needs a usage description for the camera
  (barcode scanning) and Bluetooth (printers) in `Info.plist`.
- **Testing.** Layout, keyboard and back-swipe pass on a real iPhone.

### P0: basics shops need

| # | Feature | Why |
|---|---|---|
| 1 | **Cash flow** (see below) | Owners' first question is "where did my money go?". No benchmark competitor answers it in USD and LBP. It reuses sales, customer payments and expenses the app already records. |
| 2 | **Refunds, returns and voids** | A wrong sale can't be undone today: stock, revenue, customer balances (and cash flow) stay wrong. Must put stock back and adjust the customer balance, offline too, using the existing reject-and-rollback sync pattern. |
| 3 | **Cash in USD and LBP, with change** | Amount received in each currency, change due in the currency the cashier picks, and one sale split across cash, card and credit. Everyday reality in Lebanon that the global apps can't do. |
| 4 | **Barcode scanning with the phone camera** | Faster checkout and adding products. Needs a scanner package (new dependency) and a `barcode` column (Supabase plus a Drift migration). |
| 5 | **Whole-sale discounts** | "10% off" or rounding the LBP total; the per-item price override is too slow for that. |

Suggested order: refunds → USD/LBP cash with change → cash flow step 1, so the
cash book is right from its first day.

### Cash flow in detail

Three steps, each usable on its own.

**Step 1: cash book and overview**
- **Money in, automatic:** cash and card sales; money customers pay back on
  their credit.
- **Money out, automatic:** expenses; refunds.
- **Entered by hand:** owner takes money out or puts money in; buying stock
  from a supplier; converting LBP to USD.
- **Kept per currency and per place the money sits:** cash drawer, card /
  bank, Whish or OMT wallet.
- **On screen:** cash on hand now in USD and LBP; today's money in and out; a
  monthly in-vs-out chart.

**Step 2: daily close.** The cashier counts the drawer in USD and LBP and
compares it with what the app expects; the difference shows any shortfall.

**Step 3: looking ahead.** What customers owe you, what you owe suppliers,
recurring expenses coming up, and a simple 30-day forecast.

**Technical notes.**
- Needs a new table for money movements: a database change (Supabase plus a
  Drift schema bump and migration), so it needs approval first.
- Expenses are online-only today (`expense_service.dart`). Cash flow must work
  offline like sales, so expenses move to the offline-first sync path.
- A new permission for cash flow (owner-only by default) next to the existing
  ones in `lib/constants/permissions.dart`.

### P1: makes ShopBase competitive and keeps shops using it

- **Profit and margin report.** Each sale line already stores its cost price.
- **Debt reminders on WhatsApp** for customers who owe money, built on the
  existing credit balances and WhatsApp sharing.
- **Product import from a spreadsheet and report export** (through the phone's
  share menu): removes the pain of typing hundreds of products on a phone.
- **Product photos and variants** (size, colour).
- **Held or parked sales.**
- **Suppliers, purchase orders and stock counts.** Supplier payments feed the
  cash flow's "what I owe".
- **Quick PIN switch between cashiers** on a shared phone.
- **Arabic and right-to-left layout.** **Done** (`feature/arabic-rtl`,
  December 2026).
- **AI business assistant.** See "AI business assistant" below.
- **VAT (11%)**, for shops registered for VAT.

### AI business assistant

**Status:** agreed idea, not built. Recorded on 2026-12-28, at the owner's
request. Suggested place: P1, after cash flow.

**What it is.** A chat for the owner and admins, in English or Arabic, that
answers questions about their own business, for example:
- "How much did I sell last month?"
- "Who are my top 5 customers?"
- "Which products are running low in the Hamra branch?"

**Step 1: Text-to-SQL.**
- An AI model turns the question into one read-only SQL query over the
  business's Supabase tables (see "Backend tables" in the README).
- The query runs, and the model explains the result in plain language, with
  amounts in USD and LBP.

**Step 2: RAG, only if needed.** For questions plain SQL answers badly:
- how-to questions ("how do I transfer stock?"), answered from help text;
- fuzzy matches on product or customer names.

Embeddings could live in Supabase (`pgvector`).

**Safety, required before building.**
- **API key stays on the server:** it runs in a Supabase Edge Function, so
  the AI provider's API key never ships inside the app.
- **Database access:** a read-only database role, with row-level security
  that limits every query to the asking user's business.
- **Query limits:** only one `SELECT` per question, with a row limit and a
  timeout; anything else is refused before it runs.
- **Logging:** the generated SQL is logged so wrong answers can be reviewed.
- **Who can use it:** owner and admins by default; staff only with a new
  permission next to the others in `lib/constants/permissions.dart`.

**What to check before building.**
- **Online only:** it needs a connection; the screen should say so offline,
  using `OfflineScopeBoundary`.
- **Provider, model and cost:** which AI provider and model, the cost per
  question, and whether usage is capped per business or plan.
- **Privacy:** business data is sent to the AI provider, so owners need a
  short notice, and possibly an opt-in.
- **Where it lives:** the side menu or the dashboard.
- **Re-check the stack:** the Edge Function and `pgvector` choices above must
  be re-checked when this is actually planned.

### If an investor comes in: printing

- **Receipts on a Bluetooth printer connected to the phone.** Pick the printer
  model to give shops first (iPhone and Android support), then build for it.
- **Barcode label printing** on the same printer, if the model supports it.
- Until then, the WhatsApp receipt covers digital receipts.

### P2: later, inside the phone app

- Loyalty points and store credit.
- Whish or OMT payments at checkout.
- Smart reorder suggestions from sales speed and low-stock data.
- Location details (address, map, facility type), now `ComingSoon`.

### Scale-up: future work

- Customer-facing display showing the totals.
- Web back office or tablet version.
- Online store or WhatsApp ordering link.
- Gift cards.
- Several phones working together at one counter.
