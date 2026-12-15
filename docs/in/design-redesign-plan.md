# Plan — COAST MFI visual redesign (app-wide design system)

Source: client feedback to make the whole app look modern, elegant and professional — colour theory and combination, buttons, app bar, type and the rest.

## Direction

**"Field tool, dressed for trust."** A microfinance officer works outdoors, one-handed, on a low-end Android handset, reconciling money against a paper register. The app must *feel* calm and credible at a glance, then get out of the way while they work. So the look is **confident navy chrome + one disciplined brand blue**, not decoration.

- **Register:** product (an instrument, not a landing page). Consistency and speed beat flourish.
- **Emotional arc:** *arrival* → assured and legible; *mid-collection* → quiet, dense, fast to scan; *completion* → a clear green "done".
- **Commitment level:** *statement* on hero surfaces (login, dashboard header, drawer), *whisper* everywhere work happens — the accent stays rare enough to mean something.

### Signature elements (what makes it read custom, not default-Material)
1. **Deep-navy "ink" chrome** under the brand blue — a two-tone identity (navy + blue), not a single flat blue.
2. **One gradient hero surface**, defined once (`brandGradient`) and reused by login, the dashboard header and the drawer.
3. **Blue-tinted shadows** (never grey) on elevated surfaces — a tell you feel before you notice.
4. **Generous radii** (cards 16–20, sheets 24, chips pill) and a 4-based spacing rhythm.
5. **Two-tier app bar:** a brand hero bar for home/login, a flat surface bar for detail screens.
6. **Pill status chips** (colour + icon + text, never colour alone) as the app's status vocabulary.

### Tells to refuse
Default-Material grey cards with hairline borders everywhere; indigo/violet CTAs; blue→cyan or purple gradients; a flat Roboto-everything with a dozen hand-written font sizes; three different corner radii in one screen.

## Brand invariants (locked by tests — must survive)

From `test/config/theme/branding_test.dart` and `test/config/theme/bangla_typography_test.dart`:
- `AppColors.brandBlue == #006CB7`, `AppColors.brandRed == #EF413A` (sampled from the logo) — **unchanged**.
- `AppColors.primary == brandBlue` and `theme.colorScheme.primary == brandBlue`.
- `danger` vs `brandRed` channel gap `> 60` (red must stay unambiguous from error red).
- Bangla uses the bundled **Hind Siliguri** at w400/500/600/700; **no `google_fonts`**; Bangla line-height `≥ 1.35`; Bangla body sizes above the Latin defaults.
- `AppLogo` asset + launcher icons unchanged.

Redesign **around** these anchors: a deep navy ink, a tinted neutral ramp, and richer surfaces — without moving the two sampled brand colours.

## Part 1 — Colour system

Replace scattered `AppColors` constants + `ColorScheme.fromSeed` with **role tokens** behind a `ColorScheme`, so light and dark are two values of the same roles.

**Method:** derive every ramp in **OKLCH** (equal lightness steps look equal), clamp chroma at the extremes, then emit `Color(0x…)` sRGB constants (Flutter has no OKLCH).

### Ramps (new `app_palette.dart`, raw values; nothing else imports it)
- **Brand blue** (500 = `#006CB7`, the anchor): `50 #E8F2FB · 100 #CDE5F7 · 200 #9BCBF0 · 300 #63AEE6 · 400 #2E8FD9 · 500 #006CB7 · 600 #005A9A · 700 #00487A · 800 #00355B · 900 #062338`.
- **Ink / navy** (chrome, dark surfaces): `ink-700 #0D2038 · ink-800 #0A1A2F · ink-900 #071624`.
- **Neutral** (tinted a whisper toward the brand hue, chroma ≤ 0.02): `0 #FFFFFF · 25 #F8FAFC · 50 #F1F5F9 · 100 #E7EDF3 · 200 #D8E1EA · 300 #BFCBD8 · 400 #9AA9B8 · 500 #6E7E8F · 600 #55636F · 700 #3D4854 · 800 #26313D · 900 #16212B · 950 #0B141C`.
- **Semantic** keep their contrast-checked values as the light set: `success #1B7F3B · pending #B26A00 · danger #C62828 · offline #6B7A88 · due #8A4B00`; add dark counterparts (`success #4CC38A · pending #E0A33A · danger #F26B60 · offline #8B99A8 · due #E7B567`).

### Role mapping
`primary` = blue-500 (light) / **blue-300 `#63AEE6`** (dark — blue-500 is too dark on dark); `onPrimary` white/`#00243F`. Surfaces light: `surface #FFFFFF`, `surfaceContainer #F6F9FC`, `scaffold #F1F5F9`, `outlineVariant #E1E6EB`. Surfaces dark: `surface #0E1621`, `surfaceContainer #141E2B`, `surfaceContainerHigh #1B2735`, `outlineVariant #26313D`. Text: `onSurface #16212B`, `onSurfaceVariant #55636F`, `hint #93A0AC`, and dark equivalents `#E7EEF5 / #A9B8C6 / #6E7E8F`.

### Where it lives
- New `lib/config/theme/app_palette.dart` — raw ramps (private to the theme layer).
- Rewrite `lib/config/theme/app_colors.dart` — keep the **public** names widgets already use (`primary`, `surface`, `border`, `textPrimary/Secondary/Hint`, `success`, `pending`, `danger`, `offline`, `due`, `brandBlue`, `brandRed`) as **aliases into the light scheme**, so existing call sites keep compiling and the brand tests pass; add the gradient + shadow tokens.
- New `lib/config/theme/app_color_scheme.dart` — `buildLightScheme()` / `buildDarkScheme()` returning explicit `ColorScheme`s (curate `fromSeed` then override the roles above).

## Part 2 — Typography

Keep the **platform font** for Latin (native, fast, no bundle); keep bundled **Hind Siliguri** for Bangla. The modern feel comes from a *defined scale* and weight contrast, not a new face.

- New `lib/config/theme/app_typography.dart` defining a full M3 `TextTheme` for **both scripts** on one ratio (~1.25): `11 · 13 · 14 · 16 · 18 · 22 · 28 · 34 · 40`.
  - Latin: `titleLarge 20/26 w700 -0.01em` (app-bar title), `titleMedium 16/22 w600`, `bodyLarge 16/24 w400`, `bodyMedium 14/20 w400`, `labelLarge 15/20 w600` (buttons), headline steps `w700` with `-0.015…-0.02em` tracking.
  - Bangla: the current `_banglaTextTheme` (keep heights ≥ 1.35 and the size bump), re-derived to sit on the same steps.
- Money stays `MoneyText` (tabular figures) with w700 at large sizes.
- **Remove hand-written `fontSize:` literals** from screens; read from `Theme.of(context).textTheme` plus a tiny set of named roles if needed.
- Refactor the three ad-hoc gradient headers (login `_Header`, dashboard `_GreetingHeader`, drawer `_DrawerHeader`) onto shared typography and components.

> Note: `dashboardHeaderHeight()` in `dashboard_screen.dart` is a hand-tuned constant tied to current sizes. Re-tune it with the new type and re-run `test/features/dashboard/dashboard_header_test.dart` (it guards overflow at 1.0–2.0× and bn).

## Part 3 — Foundation tokens

New files under `lib/config/theme/`:
- `app_spacing.dart` — 4-based: `xs 4 · sm 8 · md 12 · lg 16 · xl 20 · xxl 24 · xxxl 32 · huge 48` (used as `AppSpacing.lg`, `EdgeInsets.all(AppSpacing.lg)`), replacing magic paddings.
- `app_radius.dart` — `sm 8 · md 12 · lg 16 · xl 20 · sheet 24 · pill 999`.
- `app_shadows.dart` — blue-tinted elevation set (`card`, `raised`, `overlay`, `hero`) — low-alpha, y-offset, no grey.
- `app_motion.dart` — `fast 150ms · base 220ms · slow 320ms`, curves (emphasized decelerate), plus a `pageTransitionsTheme` (fade-through / shared-axis) for consistent route motion.
- Iconography: prefer `Icons.*_rounded` for a softer, more modern set; keep filled variants for selected states.

## Part 4 — ThemeData (light + dark)

Rewrite `lib/config/theme/app_theme.dart` to compose the above:
- `ThemeData buildAppTheme({required bool isBangla, Brightness brightness = Brightness.light})`.
- Set `colorScheme`, `textTheme`, and every component theme to the new tokens: `AppBarTheme` (surface, elevation 0, `scrolledUnderElevation 1` **with a hairline divider**, `titleTextStyle` from `titleLarge`), `CardTheme` (radius 16, soft blue-tinted shadow + optional hairline, no grey border), `FilledButtonTheme` / `OutlinedButtonTheme` / add `TextButtonTheme` + **tonal** style (height 52, radius 12, `labelLarge`), `InputDecorationTheme` (filled `surfaceContainer`, radius 12, focus ring), `ChipTheme` (pill), `BottomSheetTheme` (radius 24, drag handle), `DialogTheme`, `SnackBarTheme`, `NavigationBarTheme`, `ProgressIndicatorTheme`, `DividerTheme`, `ListTileTheme`.
- `lib/app.dart`: add `darkTheme: buildAppTheme(isBangla:…, brightness: Brightness.dark)` and `themeMode: ThemeMode.system`.

Every component must be designed in the **9 states** (idle, hover, active/pressed, focused, loading, empty, error, disabled, overflow) — not just idle. Focus rings: 2–3px, offset, ≥3:1.

## Part 5 — Component pass (shared primitives first)

Extend / add under `lib/core/widgets/`:
- `app_button.dart` — add `tonal` and `text` variants; keep 52dp; radius 12; loading state; pressed/disabled tokens.
- New `app_card.dart` / `app_surface.dart` — one card treatment (radius 16, subtle shadow) to replace the hand-rolled `Container(decoration: …)` cards across screens.
- New `brand_header.dart` — the shared gradient hero (login, dashboard, drawer) with the `brandGradient` + `AppLogo.onBrand`.
- New `status_chip.dart` — pill badge (success/pending/danger/offline) with icon + text.
- Restyle: `sync_status_chip.dart`, `working_date_chip.dart`, `stale_data_banner.dart`, `searchable_picker.dart`, `amount_field.dart` / `inline_amount_field.dart`, `awaiting_api_screen.dart`.

## Part 6 — Screen-by-screen

Apply in this order, keeping each screen's logic untouched (styling only):
1. **Login** (`login_screen.dart`) — hero header on `brandGradient`, card lift, field + button restyle.
2. **Dashboard** (`dashboard_screen.dart`) — hero header, `_CtaCard`, `_TodayCard`, `_UploadAlert`, `_ActionTile` on the new card/type tokens.
3. **Drawer** (`app_drawer.dart`) — shared `BrandHeader`, restyled tiles.
4. **Sync** (`sync_screen.dart` + `outbox_section.dart`, `outbox_detail_sheet.dart`) — section headings, register rows, chips, dialogs.
5. **Collection** (`collection_screen.dart`, `collection_groups_screen.dart`, `collection_sheet_screen.dart`, `member_collection_row.dart`, `member_collection_detail_sheet.dart`) — the daily sheet is the densest surface: tighten the money/name hierarchy and row rhythm.
6. **Member entry** (`member_entry_screen.dart` + `member_inputs.dart`, `member_field.dart`, `member_step_tabs.dart`, `member_nav_bar.dart`).
7. **Shared overlays** — dialogs, bottom sheets, snackbars.

## Part 7 — Motion, states, accessibility

- Motion: set `pageTransitionsTheme`; animate state changes (upload alert appearing, queue groups expanding) at `base 220ms` with an eased curve; respect `MediaQuery.disableAnimations`.
- Accessibility: audit every text/background pair in **both** schemes to WCAG AA (4.5:1 body, 3:1 large/UI) — the current palette is described as contrast-checked, so **verify, don't assume**; keep 48dp targets; keep the 320px + 2.0× text-scale behaviour the existing tests enforce; never carry state by colour alone.

## Files (summary)

| Action | Path |
|---|---|
| new | `lib/config/theme/app_palette.dart`, `app_color_scheme.dart`, `app_typography.dart`, `app_spacing.dart`, `app_radius.dart`, `app_shadows.dart`, `app_motion.dart` |
| rewrite | `lib/config/theme/app_theme.dart`, `lib/config/theme/app_colors.dart` (public aliases kept) |
| edit | `lib/app.dart` (dark theme + `themeMode`) |
| new | `lib/core/widgets/app_card.dart`, `brand_header.dart`, `status_chip.dart` |
| edit | `lib/core/widgets/{app_button,money_text,sync_status_chip,working_date_chip,stale_data_banner,searchable_picker,amount_field,inline_amount_field,awaiting_api_screen}.dart` |
| edit | `lib/features/**/presentation/**` — all screens listed in Part 6 |
| tests | extend `branding_test.dart`; new `theme_test.dart` (contrast, both schemes, dark = light roles); keep `bangla_typography_test.dart`; re-tune `dashboard_header_test.dart` |

## Phasing

1. **Foundations** — palette + schemes + typography + tokens; `ThemeData` (light & dark) and `app.dart`. No screen edits yet; app adopts the new theme wholesale.
2. **Primitives** — buttons, card, brand header, status chip, inputs, money.
3. **Screens** — Part 6, top to bottom.
4. **Motion + states + a11y** — transitions, the 9 states, contrast audit.
5. **Tests + review** — contrast/unit tests, a screenshot pass in light and dark at 320/375/411/768, bn + 2.0× scale.

## Verification

- `flutter analyze` clean; `flutter test` green (all 403+ pass), with the brand and Bangla tests **unchanged and passing**.
- New `theme_test.dart`: every foreground/background pair ≥ 4.5:1 (body) / 3:1 (large, UI) in **both** schemes; dark scheme defines every role the light one does.
- Manual: run in light and dark (`ThemeMode.system`), and in `bn`; check login → dashboard → sync → collection → member entry at 1.0× and 2.0× text scale on a 320px and a 411px device; the squint test (3 most important things visible) on the dashboard and the daily sheet.
- Confirm no `google_fonts`, no new runtime downloads, and no colour hard-coded outside the theme layer.

## Deliverable

After approval, save this plan to `docs/in/design-redesign-plan.md` (plan-mode copy: `~/.commandcode/plans/app-redesign-plan.md`).

## Open items (confirm, then build)

- Dark mode follows `ThemeMode.system` — okay, or a manual in-app toggle too?
- Keep the rounded icon set (`Icons.*_rounded`) or stay on the current outlined/filled mix?
