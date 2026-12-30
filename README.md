# FinTrack

**Offline personal finance** · Dart · Flutter

<table>
<tr>
<td width="48%" valign="top"><img src="docs/artwork/cover.webp" alt="An illustrated pocket ledger, coins and pencil on an indigo desk" width="100%"></td>
<td width="52%" valign="top">
<h3>Project overview</h3>
<p>Mobile application source</p>
<p>Inspect the screenshots and run the paise example.</p>
<p><a href="lib/providers/expense_provider.dart">Expense provider</a> · <a href="test/expense_provider_test.dart">Persistence tests</a></p>
<p><a href="ENGINEERING_GUIDE.md">Engineering notes</a> · <a href="https://github.com/svsramakrishnanaidu-rgb/fin-tracker/actions">Build history</a></p>
</td></tr>
</table>

[Screenshots](#app-preview) · [Architecture](#architecture) · [Privacy](#privacy-and-data)

---

An offline-first Flutter expense journal for rupees. Add an expense, edit its category, and see the dashboard and monthly summaries update from the same saved records. Amounts stay in integer paise from entry to aggregation.

[App screenshots](#app-preview) · [Try the currency example](#follow-the-money) · [Engineering guide](ENGINEERING_GUIDE.md) · [Flutter checks](.github/workflows/flutter-quality.yml)

## What happens when you tap Save

~~~mermaid
flowchart TD
    E["Enter a rupee amount"] --> P["Parse into paise"]
    P --> V{"Valid positive amount?"}
    V -->|No| X["Correct the entry"]
    V -->|Yes| L["Build the next expense list"]
    L --> W{"Local write succeeds?"}
    W -->|Yes| R["Publish list and refresh totals"]
    W -->|No| K["Keep the previous list"]
~~~

The provider persists the proposed list before replacing its in-memory state. On success it reindexes entries by date, using creation time to order ties. Editing an existing ID replaces that record, so the old amount does not get counted twice. [Expense provider](lib/providers/expense_provider.dart) · [Persistence layer](lib/services/expense_storage_service.dart)

## Follow the money

From the repository root, install the Flutter package dependencies and run the example with Dart. It imports the same parser and formatter used by the app.

~~~sh
flutter pub get
dart examples/paise_total.dart 125.50 49.25
~~~

~~~text
17475 paise = ₹174.75
~~~

The two inputs contribute 12,550 and 4,925 paise. Converting back to rupees happens only for display. For larger totals, the formatter keeps the last three rupee digits together, then groups the remaining digits in pairs. [Example program](examples/paise_total.dart) · [Formatting code](lib/utils/formatters.dart) · [Currency tests](test/expense_model_test.dart)

## Run on a device

~~~sh
flutter pub get
flutter test
flutter run
~~~

Use a Flutter SDK compatible with the [Dart constraint](pubspec.yaml). The app stores its expense records locally through shared preferences. Clearing app storage can remove the journal. [Storage behavior tests](test/expense_provider_test.dart)

## App preview

*Screenshots below are included in this repository and show the app's own UI.*

<table>
<tr>
<td width="33%" align="center"><img width="100%" src="docs/screenshots/01-dashboard-dark.png" alt="FinTrack dark dashboard"/><br/><b>Dashboard · dark</b></td>
<td width="33%" align="center"><img width="100%" src="docs/screenshots/02-add-expense.png" alt="FinTrack add expense screen"/><br/><b>Add expense</b></td>
<td width="33%" align="center"><img width="100%" src="docs/screenshots/04-summary.png" alt="FinTrack spending summary"/><br/><b>Spending summary</b></td>
</tr>
<tr>
<td align="center"><img width="100%" src="docs/screenshots/03-expense-detail.png" alt="Expense detail screen"/><br/><b>Expense detail</b></td>
<td align="center"><img width="100%" src="docs/screenshots/05-settings.png" alt="FinTrack settings"/><br/><b>Theme settings</b></td>
<td align="center"><img width="100%" src="docs/screenshots/07-dashboard-light.png" alt="FinTrack light dashboard"/><br/><b>Dashboard · light</b></td>
</tr>
</table>

More screenshots: [Light settings](docs/screenshots/06-settings-light.png) · [Storage error state](docs/screenshots/08-error-state.png) · [Empty state](docs/screenshots/09-empty-state.png)

<details>
<summary>Full project reference, implementation notes and limitations</summary>

## What is FinTrack?

FinTrack helps people **capture daily spending, understand where their money goes, and review category-wise trends**, without requiring an account or online sync. Its UI emphasizes readable summaries, polished motion, and adaptable light and AMOLED-inspired dark themes.

Unlike a banking app, FinTrack is a **local expense journal**. It does not connect to banks or process payments.

## Features

| Feature | How it works |
| --- | --- |
| **Expense management** | Add entries with amount, category, date and optional note; view and edit expense details |
| **Overview dashboard** | Review expenses and current totals at a glance |
| **Spending insights** | Explore category breakdowns, totals and a chart-driven summary |
| **Adaptive visual themes** | Switch between available theme presets, including AMOLED-style dark and light variants |
| **Local persistence** | Save JSON-serialized expense entries using `shared_preferences` |
| **Responsive state** | Provider-based updates keep screens consistent after edits |
| **Helpful states** | Includes loading, empty, storage-error and retry experiences |
| **Precision** | Amounts are stored as integer minor currency units (paise) to reduce rounding errors |

## Technology

| Layer | Tools |
| --- | --- |
| App framework | Flutter + Dart |
| UI components | Material UI, Google Fonts, custom themes and animations |
| State management | `provider` |
| Local persistence | `shared_preferences` + JSON |
| Formatting | `intl` |
| Charts | `fl_chart` |
| Tests | `flutter_test` and existing model/provider/widget test files |

## Get started

### Requirements

- Flutter SDK compatible with the Dart constraint in [pubspec.yaml](pubspec.yaml)
- Android Studio / Android emulator, Chrome, or another supported Flutter device
- Flutter and Dart installed and available on your PATH

```bash
git clone https://github.com/svsramakrishnanaidu-rgb/fin-tracker.git
cd fin-tracker
flutter pub get
flutter run
```

To preview locally in a browser (Flutter web development):

```bash
flutter run -d chrome
```

**Note:** A local browser preview is not the same as a publicly deployed website. No verified public FinTrack demo URL is currently documented in this repository.

### Quality checks

```bash
flutter analyze
flutter test
flutter build web
```

The [Flutter quality checks](.github/workflows/flutter-quality.yml) workflow runs analysis and tests on pushes and pull requests to `main`. The web build command is a separate local check; the current workflow does not run it. The workflow badge above reflects the latest recorded run; a configured check is not proof of success until GitHub Actions completes.

## Architecture

```text
lib/
  main.dart         App bootstrapping and provider registration
  models/           Expense and category data models
  providers/        Expense + theme state
  services/         Local storage abstraction and persistence
  screens/          Home, summary, settings, add, and detail views
  widgets/          Reusable cards, charts, selectors, states
  theme/            Brand themes and design tokens
  utils/            Helpers
test/               Model, provider and widget tests
docs/screenshots/   UI screenshots
web/                Flutter web shell and icons
```

### Data flow

```text
User adds or edits an expense
            ↓
ExpenseProvider (ChangeNotifier)
            ↓
SharedPreferencesExpenseStorageService
            ↓
JSON saved to the current device
            ↓
Dashboard + summary refresh
```

## Privacy and data

FinTrack works without an app account or a hosted database. Expense entries remain in the local app storage used by the current installation. The storage implementation uses `shared_preferences`, which **is not encrypted storage**; don't treat it as protection against device compromise. Clearing app or browser storage, uninstalling, or changing devices may remove records. There is **no bank integration, automatic backup, or cross-device synchronization** in this version.

## Reviewer walkthrough

Use fictional expenses rather than real financial information.

| Scenario | Expected behavior to check |
| --- | --- |
| Add an expense | Amount, category, date and optional note appear in the expense list |
| Edit the entry | Dashboard and summary reflect the updated value |
| Restart the application | Saved entries reload from the same installation |
| Switch appearance | Interface remains readable in light and dark themes |
| Start with no saved entries | Empty-state guidance is understandable |

This is a suggested manual acceptance checklist, not a completed test report. Run the existing Flutter tests and inspect the workflow results for automated evidence.

### Troubleshooting local setup

- Run `flutter doctor` if Flutter reports missing SDK or platform tools.
- Use `flutter devices` to see available targets and `flutter run -d chrome` for a local web preview.
- Keep machine-specific Android SDK paths in ignored local configuration files.
- If testing persistence, use a disposable browser profile or emulator rather than clearing real user data.

## Project links

- **Source repository:** [GitHub · fin-tracker](https://github.com/svsramakrishnanaidu-rgb/fin-tracker)
- **See the app:** [Screenshot gallery](#app-preview)
- **Published website:** Not currently documented. The app can be run locally with Flutter; a future hosted demo should be linked only after it has been deployed and verified.
- **Creator:** [Sandu Venkata Siva Ramakrishna](https://github.com/svsramakrishnanaidu-rgb)

## Next improvements

- [ ] Publish a verified browser demo or distributable release
- [x] Configure CI for `flutter analyze` and `flutter test` ([workflow](.github/workflows/flutter-quality.yml); check [latest runs](https://github.com/svsramakrishnanaidu-rgb/fin-tracker/actions/workflows/flutter-quality.yml) for results)
- [ ] Add optional export/import or backup before relying on long-term storage
- [ ] Expand accessibility and platform tests

<div align="center"><sub>Built with a focus on everyday usability, visual craft, and transparent local-first data handling.</sub></div>

## Engineering guide

[Explore working mechanisms, architecture diagrams and acceptance criteria](ENGINEERING_GUIDE.md). The guide distinguishes documented functionality from proposed improvements and tests that still require execution.

</details>
