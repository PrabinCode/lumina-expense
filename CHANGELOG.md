# Changelog

All notable changes to this project will be documented in this file.

The format is a modified version of [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
- `Added` - for new features.
- `Changed` - for changes in existing functionality.
- `Improved` - for enhancement or optimization in existing functionality.
- `Removed` - for now removed features.
- `Fixed` - for any bug fixes.
- `Other` - for technical and release chores.

## [v1.13.0] - 2026-12-23
### Added
- **Goal celebration**: reaching a savings goal now fills the bar, pops the tick with a short confetti burst and a firm vibration, and shows its own "Goal reached" message. The goal stays under "In Progress" for a moment before it moves out.
- **New transaction reveal**: a transaction you just saved slides into Recent Transactions with a brief highlight.

### Improved
- **Balance ticker**: digits roll up when the balance rises and down when it falls, and stay lined up when the amount gains or loses a digit. Screen readers now read the whole amount.
- **Progress bars** (budgets, goals, debts, category spending, health score): bars and their colours glide to the new value. Changes made while a screen is hidden play when you open it.
- **Toasts**: messages slide in and out instead of popping.
- **Bottom navigation**: a quick fade and a light haptic when you switch tabs.

### Changed
- The Play Store review prompt for a completed goal now waits until the celebration ends, and further deposits to a goal that is already complete no longer count towards it.
- **What's New in Lumina** (Settings › About & Support) now shows the v1.13 highlights.

---

## [v1.12.1] - 2026-11-27
### Fixed
- **Feedback & Bug Report sheet** (based on user feedback):
  - The "Share Log File" and "Send" buttons no longer slide under the system navigation bar after the keyboard closes.
  - Tapping outside the sheet, pressing Back or tapping the new close (X) button now asks "Discard feedback?" when a message, email or screenshot has been entered, instead of silently losing it.
- **Add / Edit Transaction sheet**:
  - Back or tapping outside now asks "Discard transaction?" when an amount, title, note, tag or receipt has been entered.
  - When editing, "Discard changes?" appears only if something was actually changed. Saving still closes the sheet straight away.
  - Swipe-down-to-close is disabled on both sheets so unsaved input can't be lost by an accidental drag.
- **Bottom sheets and the navigation bar**: 8 more sheets now keep their last row above the system navigation bar on edge-to-edge devices (Analytics drill-downs, Budget details, Recycle Bin item details, batch Assign Category/Account, Theme selection, Net Worth breakdown).

### Changed
- **What's New in Lumina** (Settings › About & Support) now shows the v1.12 highlights.

---

## [v1.12.0] - 2026-11-20
### Added
- **Swipe-to-Delete Confirmation** (based on user feedback):
  - Swiping left on a transaction, budget or debt now asks "Move to Recycle Bin?" before deleting, showing the item name and amount (amounts stay hidden when the privacy mask is on).
  - "Don't ask me again" checkbox turns the confirmation off; a toast explains where to turn it back on.
  - Applies to Home recent transactions, Analytics transaction lists, Budgets and Debts. Right-swipe to edit and the UNDO toast are unchanged.
- **Quick Gestures Onboarding Slide**:
  - New animated demo of a sample transaction row showing swipe right (Edit), swipe left (Trash) and long-press (Select), with live captions. Users can drag the row themselves; nothing is saved.
- **App Tour & Guide**:
  - Settings › App Tour & Guide now opens a browsable guide with 8 expandable topics: Quick Gestures (with live demo), Adding Transactions, Receipts & Scanning, Budgets/Goals/Debts, Analytics & Health Score, Backup & Recycle Bin, Security & Privacy, and Where Settings Live.
  - Each topic has "Go there" shortcuts to the relevant screen, plus a "Replay Welcome Tour" button.
- **Separate debug build** (`com.prabincode.luminaexpense.dev`, "Lumina Dev") so test builds install alongside the Play Store app.

### Changed
- **Onboarding stays at 4 slides**: Tracking and Analytics slides merged into a single "Track & Understand" slide to make room for Quick Gestures.
- **"Regional & Formatting Preferences" renamed to "App Preferences"**, with a new Gestures & Behavior section containing the swipe-delete confirmation toggle.
- **Update checks are Google Play only**: removed the GitHub releases link from the update dialog to comply with Google Play's Device and Network Abuse policy.

### Improved
- **Android 15/16 readiness**:
  - Edge-to-edge display enabled on all Android versions.
  - Phones stay portrait while tablets and foldables can rotate (Android 16 large-screen requirements); removed the fixed portrait lock on the crop screen.
  - Add Transaction sheet scrolls on short or landscape screens; main navigation respects side system bars and cutouts.
- **Smaller release builds** via R8 optimized resource shrinking.

### Fixed
- **Subscriptions & Bills row overflow**: long account names no longer overflow the card (`RIGHT OVERFLOWED BY 5.0 PIXELS`); the account and frequency line now truncates with an ellipsis.

### Other
- Updated onboarding widget test for the new slide order.
- Store screenshot capture test is now opt-in (`--dart-define=CAPTURE_SCREENSHOTS=true`) so regular test runs and CI no longer rewrite PNGs.

---

## [v1.11.0] - 2026-10-07
### Added
- **Total Net Worth & Multi-Wallet Financial Breakdown Sheet**:
  - Interactive tap on the Dashboard Total Net Worth card opens a comprehensive modal bottom sheet (`NetWorthBreakdownSheet`).
  - Added subtle `"Wallets ›"` indicator badge on the Net Worth card for clear affordance.
  - Implemented `watchAccountsFinancialStats()` reactive stream engine in `AccountRepository` computing real-time Drift SQLite balances, current month income, expense, and net cash flow per wallet/account.
  - Proportional multi-segment Wealth Allocation Bar visually displaying each wallet's share of total net worth with individual account color accents.
  - Detailed account cards with 3-column micro-metrics strip (`This Month In`, `This Month Spent`, `Net Flow`) and direct navigation to account management.
- **Smart Insights Radar in AppBar & Modal Bottom Sheet**:
  - Re-architected Smart Insights Radar from an inline card into a dedicated top-right AppBar action button with purple accent (`auto_awesome`) beside the period transactions button.
  - Opens `_showSmartInsightsSheet` with live anomaly detection, spending spikes, and savings habit analysis for the filtered timeframe.
  - Added twin micro-action pill buttons (`Transactions` & `Insights Radar`) in the Financial Summary card for rapid inline access.
  - Added an "All Clear & Steady" empty state when no spending spikes or anomalies are detected.
  - Reduced screen clutter and body vertical bloat by over 250px, bringing 6-month cash flow charts and category trends directly above the fold.
- **Ultra-Compact Timeframe & Date Navigation Bar**:
  - Consolidated the previously separate Timeframe Selector and Date Navigation Bar into a single compact, double-tiered card (~63px height, saving ~50px of vertical space).
  - Segmented pills for Week, Month, Quarter, and Year with hairline divider and compact chevrons.

### Improved
- **Onboarding Name & Email Personalization**:
  - Updated placeholder hints on onboarding personalization slide: Name hint changed to `e.g. PrabinCode` and Email hint to `e.g. prabin@pcshrestha.com.np`.

### Fixed
- **Backup & Restore Horizontal Overflow Safeguards**:
  - Fixed horizontal layout overflow (`OVERFLOWED BY 0.601 PIXELS`) on the "Automatic Backups & Retention" header row by wrapping section title in `Expanded` and using a compact `Run Now` action button.
  - Applied `Expanded` text wrapping and compact button styling to "Saved Backups" header row to guarantee responsive safety on all screen widths.

---

## [v1.10.0] - 2026-10-04
### Added
- **Regional & Formatting Preferences Suite**:
  - **Number Grouping**: Choose between South Asian / Nepali Lakhs and Crores (`12,34,56,789.00`) and International standard (`123,456,789.00`).
  - **Customizable Date & Time Formats**: User-selectable date display (`DD/MM/YYYY`, `MM/DD/YYYY`, `YYYY-MM-DD`, `DD MMM YYYY`, `MMM DD, YYYY`) and clock formats (12-Hour AM/PM vs. 24-Hour Military).
  - **Currency Symbol Placement**: Configurable symbol placement (Prefix before amount vs. Suffix after amount).
  - **Decimal Display Modes**: Options for Always 2 Decimals (`.00`), Hide if Whole Number, or Integers Only (Rounded).
  - **First Day of the Week**: Choose between Sunday (standard in Nepal/US) and Monday (ISO standard).
  - **Tap-to-Select Modal Sheets**: Sleek bottom sheets with radio checks and live formatted previews for every setting.
- **Intelligent Receipt OCR & Smart Proximity Scanning**:
  - **Smart Proximity Date Disambiguation**: Intelligently resolves ambiguous receipt dates (e.g., `10/02/2026` as October 2 vs. Feb 10 based on proximity to current date).
  - **Configurable Ambiguous Date Strategies**: Smart Proximity (Recommended), Follow App Format, Day First (DD/MM), or Month First (MM/DD).
  - **Scan Items into Note & Remarks**: Optional toggle to auto-fill Note & Remarks with item descriptions and quantities extracted from receipts.
  - **Receipt Image Privacy & Cropping**: Built-in image cropping tool, `.nomedia` storage protection to keep receipt images hidden from public Android photo galleries, and efficient image compression.
- **Integrated 4-Column Calculator Keypad**:
  - Built-in arithmetic evaluation (`+`, `-`, `×`, `÷`) directly within transaction input with live evaluation preview badge.

### Fixed
- **Budget Card Large Number Safeguards**: Added text truncation and flexible wrapping safeguards to budget headers and remaining allowance cards to prevent layout breaks on large numbers.
- **Number Grouping Alignment**: Fixed setting tile layout and horizontal spacing in preferences screen.

---

## [v1.9.0] - 2026-09-16
### Added
- **Complete Multi-Sheet Native Excel Workbook (`.xlsx`) Export**:
  - Direct generation of formatted, multi-sheet `.xlsx` workbooks containing 100% of user financial data.
  - Dedicated sheets for **Summary / Net Worth Metrics**, **Transactions**, **Accounts & Wallets**, **Category Budgets**, **Debts & Loans**, **Debt Repayments**, **Savings Goals**, **Goal Contributions**, **Recurring Subscriptions**, and **Categories**.
  - One-tap "Export Excel (.xlsx)" saving to local backups and "Share Excel" via native system share sheet.
- **Persistent User Settings in JSON Backup & Restore (Schema Version 6)**:
  - User profile name and email, global currency selection, theme preferences, privacy mask setting, and auto-backup schedules are now backed up in JSON snapshots and automatically restored across devices, with full backward compatibility for legacy v1–v5 backups.

### Fixed
- Fixed unhandled `PASSWORD_REQUIRED` exception when selecting encrypted `.lumina.enc` backups via system file picker, allowing the decryption password prompt and confirmation preview to trigger cleanly.

### Improved
- Polished Backup & Restore screen with dedicated action buttons for Excel, JSON, and CSV export and sharing.

---

## [v1.4.0] - 2026-09-01
### Added

- **Advanced Financial Analytics Intelligence Suite**:
  - **Multi-Period Timeframe Switcher**: Seamlessly switch between Week, Month, Quarter, and Year with responsive date range navigation.
  - **6-Month Comparative Cash Flow Trend**: Side-by-side comparative bar chart visualizing monthly Income vs. Expense and net cash flow trajectory.
  - **Day-of-Week Spending Heatmap**: 7-day distribution identifying peak spending habits across weekdays and weekends.
  - **50/30/20 Macro Budget Analyzer**: Automatic classification of expenditures into Needs (50%), Wants (30%), and Savings/Debt (20%) with a 3-part progress indicator.
  - **Category Month-over-Month (MoM) Growth Trends**: Category breakdown displaying percentage growth/reduction badges against prior month.
  - **Tag Spending Matrix**: Grouped expenditures by hashtags (`#groceries`, `#bills`, `#vacation`).
  - **Cumulative Spending Velocity & Daily Burn Rate**: Line curve comparing current month's day-by-day burn rate against the previous month and budget guidelines.
  - **Top Merchants & Payees Leaderboard**: Ranked merchant breakdown with transaction counts and category indicators.
- **Historical Period Transaction Explorer in Analytics**: Tap "Browse all transactions in this period" or any category in the Category Trends list / Donut chart to view and search itemized historical transactions.
- **Category Expense Breakdown & Month Navigation in Budgets**:
  - Month switcher in Budgets screen to track spending performance across any month.
  - Total Monthly Budget Overview card with live remaining surplus/deficit.
  - Category spending progress with transaction count badges and tap-to-view itemized transaction sheets.
- **5-Second "UNDO" Action on Deletion**: Retains in-memory snapshots before single swipe deletions or multi-select batch deletions, presenting a 5-second SnackBar with an `UNDO` action to restore records and splits atomically.

---

## [v1.3.0] - 2026-09-01
### Added


- **Privacy Mask & Public Shield**: One-tap eye toggle in Dashboard and long-press on balance cards to instantly obscure financial balances (`$••••`) in public environments.
- **App Launcher Quick Shortcuts**: Static Android shortcuts (`shortcuts.xml`) with `lumina://` deep links for instant "Add Expense", "Add Income", and "Health Score" entry from home screen.
- **Advanced Boolean & Prefix Power Search**: Full query engine with prefixes (`cat:`, `acc:`, `tag:`, `note:`, `type:`, `amount:`, `date:`), comparative operators (`>`, `<`, `<=`, `>=`), negation (`-`), and logical operators (`&&`, `||`) with live token suggestions.
- **Batch Operations & Multi-Select Toolbar**: Long-press on transactions to activate multi-select mode with floating action bar for bulk category reassignment, wallet transfer, tagging, and batch deletion.
- **Database Maintenance & Storage Optimizer**: In-app maintenance suite with real-time SQLite storage stats, `VACUUM` defragmentation, `ANALYZE` query planner optimization, `PRAGMA integrity_check`, and temporary cache purging.
- **AES-256 Encrypted Backups**: Optional PBKDF2 SHA-256 + AES-256 CBC cipher encryption for local `.lumina.enc` archives and native share exports with password prompt on restore.
- **Curated Designer Theme Palettes**: Curated designer palettes including *Catppuccin Mocha*, *Tokyo Night*, *Nord Frost*, *Forest Emerald*, *Slate Emerald*, and *Pure Pitch Black AMOLED*.
- **Universal Bank CSV & App Migration Wizard**: Universal CSV importer with automatic header detection, interactive column dropdown mapping, dry-run balance preview, and auto-category creation from external apps (Cashew, Ivy Wallet, Monefy).

---


## [v1.2.0] - 2026-09-01
### Added
- Categorized Settings architecture grouping features into **Financial Tools** and **Preferences** ([@PrabinCode](https://github.com/PrabinCode))
- Multi-slide interactive onboarding walkthrough with feature highlights and settings tour ([@PrabinCode](https://github.com/PrabinCode))
- In-app feedback and bug reporting sheet with native system log attachments and device diagnostics ([@PrabinCode](https://github.com/PrabinCode))
- Dedicated standalone Privacy Policy sub-route and regulatory disclosure sheet ([@PrabinCode](https://github.com/PrabinCode))
- In-app system diagnostics inspector displaying database statistics, device environment, and app versioning metadata ([@PrabinCode](https://github.com/PrabinCode))

### Improved
- Polished settings navigation hierarchy with distinct icon badge categories and unified Material 3 card styling ([@PrabinCode](https://github.com/PrabinCode))
- Refreshed high-resolution Play Store showcase screenshots with authentic financial dataset seeder ([@PrabinCode](https://github.com/PrabinCode))
- App launcher icon and brand assets alignment for Google Play release submission ([@PrabinCode](https://github.com/PrabinCode))

### Fixed
- Fixed Privacy Policy navigation tile misdirection by routing to a dedicated standalone viewer ([@PrabinCode](https://github.com/PrabinCode))

### Other
- Bumped app release version to `1.2.0+3` for production release ([@PrabinCode](https://github.com/PrabinCode))

---

## [v1.1.0] - 2026-08-17
### Added
- Overhauled Backup & Restore architecture with dedicated persistent storage management:

  - Custom storage folder selection with SAF and direct device `Downloads` directory options ([@PrabinCode](https://github.com/PrabinCode))
  - In-app local backup browser with metadata inspector and snapshot preview before restoring ([@PrabinCode](https://github.com/PrabinCode))
  - Automatic backup pruning mechanism to keep the latest historical snapshots ([@PrabinCode](https://github.com/PrabinCode))
- Official Lumina Expense brand identity, vectors, and adaptive launcher icons ([@PrabinCode](https://github.com/PrabinCode))
- Dynamic multi-currency selector supporting 30+ global fiat currencies with localized formatting ([@PrabinCode](https://github.com/PrabinCode))
- Interactive drag-and-drop category reordering with persistent custom sorting ([@PrabinCode](https://github.com/PrabinCode))
- Permanent Android production release keystore configuration for seamless Google Play and APK updates ([@PrabinCode](https://github.com/PrabinCode))

### Improved
- Biometric App Lock unlock flow with lifecycle observer and screen transition guards ([@PrabinCode](https://github.com/PrabinCode))
- SharedPreferences theme mode persistence and seamless dark mode transitions ([@PrabinCode](https://github.com/PrabinCode))

### Fixed
- Fixed race condition in biometric authentication prompt on app resume ([@PrabinCode](https://github.com/PrabinCode))
- Fixed AAPT2 resource compilation error by re-encoding app logo and launcher assets to genuine 32-bit PNG format ([@PrabinCode](https://github.com/PrabinCode))

---

## [v1.0.0] - 2026-08-16
### Added
- **Initial Release** of **Lumina Expense** — 100% Offline-First, zero cloud lock-in, privacy-centric personal finance manager ([@PrabinCode](https://github.com/PrabinCode))
- **Fast 3-Tap Transaction Entry**:
  - Built-in numeric keypad with instant inline math calculation
  - Support for Expenses, Incomes, and Account Transfers
  - Multi-category Split Transactions with real-time budget allocation
- **Smart Financial Health Score**:
  - Algorithmic 0–100 health gauge assessing savings rate, budget discipline, debt burden, and runway
  - Personalized actionable financial insights card on Dashboard
- **Security & Privacy Shield**:
  - Biometric fingerprint/face lock with configurable auto-lock timeout
  - Privacy Shield covering app contents in Android recent apps switcher
- **Budgets & Sinking Funds**:
  - Monthly category spending caps with progressive color warnings (Green $\to$ Amber $\to$ Red)
  - Savings Goals with visual target progress, target dates, and allocation tracking
- **Subscriptions & Recurring Bills**:
  - Recurring expense scheduler with monthly burn rate calculations and auto-logging
- **Debt & Lending (IOU) Manager**:
  - "They Owe Me" and "I Owe" tracker with partial and full settlement logs
- **Local Analytics & Charts**:
  - Interactive spending distribution donut chart powered by `fl_chart`
  - Monthly net cash flow and net worth calculation
- **Data Portability**:
  - Full database JSON export/import with validation
  - Spreadsheet-compatible CSV export for Excel and Google Sheets
- **Theming**:
  - Clean Material 3 design with Light, Dark Slate, and Pitch Black True AMOLED modes

### Fixed
- Fixed `Material` canvas clipping on custom `ListTile` and `InkWell` components ([@PrabinCode](https://github.com/PrabinCode))
- Stabilized async state pump in widget test suite for CI workflow compliance ([@PrabinCode](https://github.com/PrabinCode))
