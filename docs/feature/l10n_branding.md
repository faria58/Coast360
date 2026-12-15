# Localisation & branding · #M-12

**Status: Live.** 263 keys each in `app_en.arb` + `app_bn.arb`, generated localizations, bundled Bengali font, committed palette.

## Localisation

- `config/l10n/app_en.arb` + `app_bn.arb` — **263 keys, kept in lock-step**. `untranslated_bn.txt` must stay `{}` (no untranslated keys). Add every key to both files, then `flutter gen-l10n` (regenerates `app_localizations*.dart`).
- The Bengali font **Hind Siliguri** is bundled (`assets/fonts/` — Regular/Medium/SemiBold/Bold). Never reintroduce `google_fonts`: it downloads at first use and this app is offline-first.
- `LocaleService` (`core/services/locale_service.dart`) switches en↔bn; `buildAppTheme(isBangla:)` swaps the text theme.

## Branding & palette (`config/theme/app_colors.dart`)

COAST's brand was sampled from the delivered logo, not guessed:

- `brandBlue = #006CB7` — the waves; **`primary`**.
- `brandRed = #EF413A` — the sun; reserved for the logo and error accents. **Red must never become chrome** — see `brand_colors` note: "an app that made red primary as well would leave an officer unable to tell brand chrome from a failed upload".
- `danger = #C62828` — deliberately a deeper, less saturated red than brandRed so error reads distinctly from the brand sun; used as the Material `error` and for failed-upload states.
- `pending = #B26A00` (amber), `success = #1B7F3B`, `offline = neutral grey`, `due = #8A4B00`.
- On branded surfaces use `AppLogo.onBrand` (`core/widgets/app_logo.dart`); blue/red rules are pinned by `test/config/theme/branding_test.dart`.

## Dates — every one through AppDate

`core/utils/app_date.dart` — the table every developer must not extend with a local `DateFormat`:

| Purpose | Format | Example |
| --- | --- | --- |
| Display | `dd MMM yyyy` | `03 Aug 2026` |
| Collection request | ISO 8601, midnight (spec's `MM/dd/yyyy` refused 06 Oct 2026) | `2026-08-03T00:00:00` |
| Member API | `dd-MMM-yyyy` | `10-Jun-2026` |
| Export inbound | ISO 8601 | `2026-06-10T00:00:00` |

- Both formatters are pinned to **`en_US` deliberately**: under `bn` intl emits Bangla months/digits (`০৮/০৩/২০২৬`) which would put Bangla digits on the wire and break matching with the vendor's web. Locale must not change what a date means.
- `en_US` is the one locale `intl` bundles by default — using it is what lets the app format dates without `initializeDateFormatting()` running (which would otherwise make a crash depend on startup ordering).
- Storage is UTC epoch milliseconds, never formatted strings.

## Tests

- `config/theme/branding_test.dart` (palette + on-brand rules), `core/utils/app_date_test.dart` (formats across locales, member/request round-trips).
- Fixed-height layouts with text must be tested with real insets — see Dashboard note in F-02.

## Vendor dependencies

- None structurally. The request date format was settled by the server refusing `MM/dd/yyyy` (06 Oct 2026); the rest of the upload contract still waits on an accepted POST (Blocker 8, see F-04/F-05).