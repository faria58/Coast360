# Comprehensive UI/UX Design Modernization Plan

> **Project**: COAST ERP Mobile App (COAST Foundation MFI)  
> **Target Audience**: Microfinance Field Officers & CDO working in sunlight, outdoor environments, and rural areas on varied Android devices (low-end to mid-range).  
> **Brand Anchors**: Sampled from COAST mark — Blue `#006CB7` (waves/primary), Red `#EF413A` (sun/brand mark & accent), High-Contrast Outdoor Ergonomics.

---

## 1. Executive Summary & Aesthetic Vision

The goal of this modernization is to elevate the COAST ERP mobile app into a **world-class, modern, clean, and elegant enterprise mobile application**, while strictly maintaining:
1. **Brand Authenticity**: Blue leads the interface (`#006CB7`), Red stays reserved for the official sun mark & critical alerts, and brand tests in `test/config/theme/branding_test.dart` remain 100% compliant.
2. **Field Ergonomics & Daylight Readability**: High-contrast text hierarchies, minimum 48dp+ interactive touch targets, glare resistance, and no washed-out pastel text on crucial monetary figures.
3. **Bangla & English Typography Balance**: Flawless conjunct rendering using the bundled `Hind Siliguri` font with proper line-height calibration, preventing text truncation or ugly vertical clipping.
4. **Visual Elevation**: Crisp surface elevations, subtle border contrasts, refined M3 tonal styling, premium modern buttons, expressive card micro-interactions, cohesive typography scales, and polished AppBars.

---

## 2. Color Theory & Design System Specification

### 2.1 Color Palette & Roles

```mermaid
flowchart LR
    subgraph Primary Brand
        PB["Brand Blue\n#006CB7\n(Primary Seed)"]
        PBD["Primary Dark\n#004D84\n(Headers & Depth)"]
        PBL["Primary Light / Tint\n#E7F2FA\n(Pills, Active States)"]
    end
    subgraph Semantic Accents
        BR["Brand Red\n#EF413A\n(Logo / Critical Accent)"]
        SC["Success Green\n#137333\n(Collected / Reconciled)"]
        PD["Pending Amber\n#B06000\n(Queued / Unsent)"]
        DG["Danger Red\n#C62828\n(Errors / Gap > 60 from Logo)"]
        OF["Offline Slate\n#5F6D7A\n(Neutral Status)"]
    end
    subgraph Neutral Foundations
        BG["Scaffold Background\n#F6F8FA\n(Soft Off-white)"]
        SF["Surface\n#FFFFFF\n(Card / Sheet Base)"]
        BD["Border Subtle\n#E3E8EE\n(Refined Contours)"]
        TP["Text Primary\n#1A2530\n(Crisp Charcoal)"]
        TS["Text Secondary\n#52606D\n(Subtle Muted)"]
    end
```

| Token Name | Hex Code | Purpose & Accessibility Note |
|---|---|---|
| `AppColors.brandBlue` / `primary` | `#006CB7` | Core brand identity; Primary actions, active tabs, major interactive iconography. Tested contrast > 4.5:1. |
| `AppColors.primaryDark` | `#004D84` | Gradients, status bar contrast, deep headers. |
| `AppColors.primaryLight` | `#EBF4FA` | Subtle card background tints, active item highlights, selected chips. |
| `AppColors.brandRed` | `#EF413A` | Reserved for the COAST logo sun and special brand badge accents. Never used as general primary chrome. |
| `AppColors.danger` | `#C62828` | Error states, upload failures, overdue indicators. Channel gap > 60 with `brandRed` (enforced by test). |
| `AppColors.success` | `#137333` | Confirmed collections, synced indicators, positive balances. |
| `AppColors.pending` | `#B06000` | Queued outbox items, in-flight background sync, partially paid alerts. |
| `AppColors.offline` | `#5F6D7A` | Neutral status: Indicates no internet connection without scaring the user. |
| `AppColors.scaffold` | `#F6F8FA` | Softer off-white modern backdrop to eliminate eye fatigue in sunny conditions. |
| `AppColors.surface` | `#FFFFFF` | Cards, popups, bottom sheets. |
| `AppColors.fieldFill` | `#F2F5F8` | Modern subtle text field background. |
| `AppColors.border` | `#E1E6EB` | Crisp hair-line borders for clean structure. |
| `AppColors.textPrimary` | `#16212B` | High-contrast body & header text. |
| `AppColors.textSecondary` | `#5A6773` | Contextual descriptions, metadata labels. |
| `AppColors.textHint` | `#8F9CA8` | Placeholder text. |

---

## 3. Typography & Hierarchy

### 3.1 Font Families
- **Bangla**: `HindSiliguri` (bundled locally in `assets/fonts/`). Line-height scaled (`1.35`–`1.5`) to accommodate matras and conjuncts.
- **English**: Platform native Roboto/Inter fallback.
- **Numbers / Currencies**: Rendered via `MoneyText` using standard high-legibility tabular numerals with the BDT symbol (৳).

### 3.2 Typography Scale (Modernized)
- **Display / Hero**: `28sp – 32sp`, Bold (700) — Used on auth banners or aggregate daily total figures.
- **Title Large**: `20sp – 22sp`, Semi-bold (600) — Main screen titles.
- **Title Medium**: `16sp – 18sp`, Semi-bold (600) — Section headings, card titles, AppBar titles.
- **Body Large**: `15sp – 16sp`, Regular (400) / Medium (500) — Primary field labels, member names.
- **Body Medium / Secondary**: `13sp – 14sp`, Regular (400) — Subtitles, member codes, transaction timestamps.
- **Caption / Badge**: `11sp – 12sp`, Semi-bold (600) — Status pills, counters, chips.

---

## 4. Component-by-Component Modernization Specs

### 4.1 Modern AppBar Design
* **Current State**: Plain white flat AppBar with basic typography.
* **Modernized Spec**:
  - Clean white surface with subtle elevation/scrolled-under transition (`scrolledUnderElevation: 1`, border bottom: `1px solid AppColors.border`).
  - Leading menu button with modern circular touch splash and high-visibility icon.
  - Sub-header integration: Clean horizontal padding with the `WorkingDateChip` styled as a micro pill (soft blue/slate tint: `#EBF4FA`, border: `#D1E1EF`, text: `#00508A`).
  - Cohesive page titles (`fontSize: 18`, `fontWeight: FontWeight.w600`, `letterSpacing: -0.2`).

### 4.2 Buttons (Elevated, Filled & Outlined)
* **FilledButton**:
  - Height: `52dp` (optimized for thumb tap in rugged conditions).
  - Border Radius: `12dp` (squircle aesthetic instead of sharp rectangles).
  - Background: `AppColors.primary` (`#006CB7`) with smooth tactile ripple (`splashColor: #004D84.withOpacity(0.2)`).
  - Text: `16sp`, FontWeight `w600`, White.
  - Optional subtle drop-shadow for primary CTAs (`boxShadow: [BoxShadow(color: #006CB7.withOpacity(0.24), blurRadius: 10, offset: Offset(0, 4))]`).
* **OutlinedButton**:
  - Height: `52dp`, Border Radius: `12dp`.
  - Border Side: `1.5dp` solid `#D0D9E2`.
  - Background: Transparent (or `#FFFFFF` on colored backgrounds).
  - Text: `15sp`, FontWeight `w600`, `AppColors.textPrimary`.
* **Action Icon Buttons & Segmented Chips**:
  - Consistent padding with rounded squircle containers (`borderRadius: 10dp`).

### 4.3 Form Inputs & Search Bars
* **Input Decoration**:
  - `fillColor: AppColors.fieldFill` (`#F2F5F8`).
  - Border radius: `12dp`.
  - Unfocused border: Subtle `BorderSide(color: AppColors.border, width: 1.0)`.
  - Focused border: `BorderSide(color: AppColors.primary, width: 1.8)`.
  - Search fields: Integrated rounded search pill with clear-text affordance and instant optical balance.

### 4.4 Cards & List Items (Dashboard, Collection Sheet, Sync)
* **Card Container**:
  - Radius: `16dp`.
  - Surface: Pure white `#FFFFFF` with ultra-clean subtle border `Border.all(color: AppColors.border, width: 1)`.
  - Subtle diffuse shadow: `BoxShadow(color: Color(0x08000000), blurRadius: 8, offset: Offset(0, 2))`.
* **Member Row & List Item**:
  - Polished trailing affordance with subtle action cue.
  - Clear visual indicator for collected vs. uncollected records (soft green wash `#137333` at 4% alpha, green check badge).
  - Money text cleanly formatted with tabular currency formatting.

### 4.5 Modern Navigation Drawer (`AppDrawer`)
* **Header**:
  - Refined gradient or deep navy backdrop (`AppColors.primaryDark` to `AppColors.primary`).
  - Floating COAST logo tile (`AppLogo.onBrand`).
  - Officer badge with ID, designation, and clean active status pill.
* **Drawer Items**:
  - Rounded item tiles with generous horizontal margins (`margin: EdgeInsets.symmetric(horizontal: 12, vertical: 3)`).
  - Active state pill highlighting (`color: AppColors.primaryLight`, icon & text: `AppColors.brandBlue`).
  - Destructive / Sign-out action separated cleanly at the bottom with confirmation warning.

---

## 5. Screen-Specific Polish Matrix

| Screen | Key Polish Areas |
|---|---|
| **Login Screen** | Branded header hero with subtle curved bottom clip or smooth gradient; crisp white form card with soft elevation (`blurRadius: 16`); clear language selector toggle; high-visibility sign-in button. |
| **Dashboard** | Modern header with greeting & date pill; prominent Hero Sync CTA card for empty state; Today's collection summary card with primary accent; pending upload alert card with warm amber pill styling; clean Quick Action tiles. |
| **Sync Screen** | Clean separation between "Download/Pull Data" and "Upload/Push Queue"; modern progress bar / status indicator; register cards with download action button; warning pills for un-synced data. |
| **Collection Groups Screen** | Group cards featuring member count pills, total due, and collection progress indicator bar; quick group filter/search. |
| **Collection Sheet Screen** | Top sticky date & staleness warning banner; search bar with instant filter; member rows with bold money figures, collected status badge, and tactile tap feedback. |
| **Collection Detail Modal** | Modern drag handle bottom sheet with rounded top corners (`24dp`); intuitive numpad or focused inputs; live computation of total collection amount; sticky confirm button. |
| **Member Entry Form** | Clean stepper or sectioned cards; clear error states; high-contrast date and photo attachments. |

---

## 6. Implementation Phasing & Validation Plan

### Phase 1: Theme & Design System Foundation
1. Update `lib/config/theme/app_colors.dart` with refined palette constants (subtle tints, secondary borders).
2. Modernize `lib/config/theme/app_theme.dart` (AppBar styling, Button styles, card theme, input decorations, text theme).
3. Verify test suite passes (`flutter test test/config/theme/branding_test.dart`).

### Phase 2: Core Chrome & Global Components
1. Refine `AppBar` styling and `WorkingDateChip` across screens.
2. Polish `AppDrawer` with modern rounded active item highlights and elegant header layout.
3. Enhance global widgets (`MoneyText`, `StaleDataBanner`, buttons).

### Phase 3: Screen-by-Screen Visual Polish
1. **Login Screen**: Enhance header, card elevation, and form layout.
2. **Dashboard Screen**: Elevate `_GreetingHeader`, `_TodayCard`, `_UploadAlert`, and `_CtaCard`.
3. **Collection Screens**: Polish `CollectionGroupsScreen`, `CollectionSheetScreen`, and `MemberCollectionRow`.
4. **Sync Screen**: Modernize register list, discovery cards, and upload queue status.

### Phase 4: Quality & Contrast Verification
1. Run `flutter analyze` to ensure 0 lint errors or warnings.
2. Run full test suite `flutter test` (all 39 files / 373+ tests must pass).
3. Test with both English and Bangla locales (`isBangla: true/false`).
4. Validate on device/simulator for large font scaling and high outdoor contrast.
