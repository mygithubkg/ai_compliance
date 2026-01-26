# Sentinel (AI Compliance) – Project Guide

This Flutter app is a design-forward demo of an AI compliance dashboard called **Sentinel**. It currently ships with mocked data and UI flows for authentication, onboarding, dashboards, media deepfake scanning, audit logs, and settings. The code is structured to be beginner-friendly and ready for future API wiring.

## Quick Overview
- **Frameworks**: Flutter, Provider for simple app state, Google Fonts, Lucide Icons.
- **Entry point**: [lib/main.dart](lib/main.dart) wires routes and wraps the app in `ChangeNotifierProvider<AuthProvider>`.
- **State**: `AuthProvider` holds auth + onboarding status and user/company metadata (all in-memory, no backend yet).
- **Navigation flow**: Auth → Onboarding → Main tabbed shell (Dashboard, Auditor, Deepfake, Reports, Settings).

## Current Features (and what’s mock vs. functional)
- **Auth screen** ([lib/screens/auth_screen.dart](lib/screens/auth_screen.dart))
	- Email/password login & signup forms with validation and password visibility toggles.
	- Calls `AuthProvider.login/signup` which are mocked (accept any non-empty inputs, 1s delay).
	- On success: routes to onboarding if not completed, else to dashboard.
- **Onboarding** ([lib/screens/onboarding_screen.dart](lib/screens/onboarding_screen.dart))
	- Collects company name, industry dropdown, and business description.
	- Calls `AuthProvider.completeOnboarding` (local-only) then routes to dashboard.
- **Dashboard** ([lib/screens/dashboard_screen.dart](lib/screens/dashboard_screen.dart))
	- Mock “Command Center” news feed with severity badges, categories, and time-ago labels.
	- Data is local in `_newsItems`; “Learn More” button is a visual placeholder.
- **Auditor** ([lib/screens/auditor_screen.dart](lib/screens/auditor_screen.dart))
	- Placeholder card for “Document Scanner” (no scan logic yet).
- **Deepfake Analyzer** ([lib/screens/deepfake_screen.dart](lib/screens/deepfake_screen.dart))
	- Upload-style UI with file type selector (Audio/Video/Image), animated dotted drop zone, and CTA.
	- “Initiate” shows a mock results view using `ScanResultCard`; no real file handling or ML.
- **Reports** ([lib/screens/report_screen.dart](lib/screens/report_screen.dart))
	- Mock audit log list with type icons and threat/clean badges.
	- Filtering is stubbed (button present, no logic).
- **Settings** ([lib/screens/settings_screen.dart](lib/screens/settings_screen.dart))
	- Placeholder card for future configuration options.

### What is functional now
- Screen navigation, bottom navigation bar, theming, form validation, snackbars.
- Auth + onboarding state persisted in memory for the session via `AuthProvider`.

### What is still a stub/mock
- No real auth, storage, networking, uploads, scans, or filters.
- Mock data for dashboard news and reports; deepfake results are fabricated.

## Design System
- **Palette** (see [lib/app_theme.dart](lib/app_theme.dart)):
	- Background: `#0A0E14`, Surface: `#1A1F26` (glass with opacity), Primary Accent: `#00F0FF` (electric cyan), Secondary: `#7000FF` (violet), Error: `#FF2A6D` (neon red), Text: white / light gray.
- **Typography**: Space Grotesk for headings, Inter for body, JetBrains Mono for code/data labels.
- **Components**:
	- `GlassCard` implements the frosted glass container with blur and gradient border.
	- `ScanResultCard` shows verdict banner, animated circular score, and metric chips.
- **Layout**: Dark, glassmorphic surfaces with soft shadows and neon accents; consistent 20–24 px padding.

## File Map (key app files)
- App shell: [lib/main.dart](lib/main.dart) – routes, auth wrapper, bottom nav.
- Theme: [lib/app_theme.dart](lib/app_theme.dart) – colors, typography, nav and AppBar theming.
- State: [lib/providers/auth_provider.dart](lib/providers/auth_provider.dart) – in-memory auth/onboarding data & methods.
- Screens: `lib/screens/`
	- auth_screen.dart, onboarding_screen.dart, dashboard_screen.dart, auditor_screen.dart, deepfake_screen.dart, report_screen.dart, settings_screen.dart.
- UI building blocks: [lib/widgets/glass_card.dart](lib/widgets/glass_card.dart), [lib/widgets/scan_result_card.dart](lib/widgets/scan_result_card.dart).

## App Flow (happy path)
1) Launch → `AuthWrapper` decides which screen to show.
2) If not authenticated: Auth screen (login/signup). Successful auth sets `isAuthenticated`.
3) If authenticated but not onboarded: Onboarding form. Completion sets `isOnboardingComplete`.
4) Main shell: bottom navigation across Dashboard, Auditor, Deepfake, Reports, Settings.

## How to Run
```bash
flutter pub get
flutter run
```
Target platforms: iOS/Android/Web/desktop as supported by your Flutter setup. No extra env vars or backends are required because data is mocked.

## Extending the App (next steps)
- Wire real auth/api calls in `AuthProvider` and persist tokens.
- Connect onboarding form to backend and store profile.
- Implement file picker/upload + deepfake analysis service integration.
- Replace mock dashboard/news and reports with live data.
- Add settings toggles (notifications, theme variants, org settings) and filtering for logs.
- Add tests: widget tests for forms/navigation and provider unit tests.

## Development Notes
- Uses `ChangeNotifier` for simplicity; can be swapped for Riverpod/BLoC as complexity grows.
- All “network” calls are simulated with `Future.delayed`; there is no storage across restarts.
- Colors/fonts rely on `google_fonts` and `lucide_icons` packages; ensure they’re in `pubspec.yaml`.

## Gap Analysis for MVP Transition

### Teammate A (Dashboard + Auth)
- UI ready: Dashboard feed cards with severity badges, category/time chips, CTA button; Auth flow (login/signup forms, validation, password toggles, navigation routing); Onboarding form and routing handled by AuthWrapper and bottom nav shell.
- Missing logic: No real auth/signup calls or token/session persistence in [lib/providers/auth_provider.dart](lib/providers/auth_provider.dart); no onboarding API or profile storage; dashboard items are local mocks in [lib/screens/dashboard_screen.dart](lib/screens/dashboard_screen.dart) with no fetch/refresh/pagination; “Learn More” CTA has no handler.
- Placeholders: News feed items are hardcoded; action button on dashboard does nothing; AuthProvider’s `login/signup` are simulated delays.

### Teammate B (Auditor, Deepfake, Reports)
- UI ready: Auditor screen shows glass card with scanner icon/title text; Deepfake screen has file-type tabs, animated drop zone, CTA, and mock results view using `ScanResultCard`; Reports screen lists mock audit logs with status badges and filter button shell.
- Missing logic: No file picker or PDF handling in [lib/screens/auditor_screen.dart](lib/screens/auditor_screen.dart); no filesystem access or uploads in [lib/screens/deepfake_screen.dart](lib/screens/deepfake_screen.dart)—CTA only toggles mock results and a Snackbar; no scan/analysis API calls; reports list in [lib/screens/report_screen.dart](lib/screens/report_screen.dart) is static with no backend fetch/filter/pagination; filter button is stubbed.
- Placeholders: Auditor glass card contents are purely decorative; Deepfake drop zone and “Initiate” CTA do not open pickers or process files; ScanResultCard values are fabricated; report entries are hardcoded mock logs.

### Crucial Checks
- `auditor_screen.dart` file picker: **Not implemented** (screen is a static placeholder card).
- `deepfake_screen.dart` file access: **Not implemented** (simulated UI + Snackbar; no picker, no upload, no analysis).
- `models/` folder: **Absent**. `NewsItem` is defined inline in [lib/screens/dashboard_screen.dart](lib/screens/dashboard_screen.dart); there are no shared model classes such as User or ScanLog.
