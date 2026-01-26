# Sentinel (AI Compliance) – Project Guide

Design-heavy Flutter demo for an AI compliance console called **Sentinel**. The UI is now wired to the FastAPI backend for auth, news, media/document analysis, and PDF reports while retaining the motion/visual system.

## Stack at a Glance
- Flutter with Provider state, Google Fonts, Lucide Icons, and `flutter_animate` for motion.
- Networking & storage: `http`, `flutter_secure_storage` (JWT), `file_picker` (media/docs).
- Backend base URLs: Android emulator `http://10.0.2.2:8000`, iOS/simulator/web `http://127.0.0.1:8000`.
- Entry: [lib/main.dart](lib/main.dart) wraps the app in `ChangeNotifierProvider<AuthProvider>` and wires routes.
- State: [lib/providers/auth_provider.dart](lib/providers/auth_provider.dart) calls the backend login endpoint, saves the JWT in secure storage, and keeps onboarding metadata in memory.
- Common visuals: mesh gradient background and globe painter live in [lib/widgets/visual_components.dart](lib/widgets/visual_components.dart); glass cards in [lib/widgets/glass_card.dart](lib/widgets/glass_card.dart); deepfake score UI in [lib/widgets/scan_result_card.dart](lib/widgets/scan_result_card.dart).

## App Flow (happy path)
- Launch → `AuthWrapper` decides: unauthenticated users see Auth, onboarded users land on Dashboard.
- Auth → Onboarding → Dashboard → other tabs (Auditor, Deepfake, Reports, Settings) via in-app navigation. No persistent storage beyond runtime.

## Screens and Behaviors
- Auth ([lib/screens/auth_screen.dart](lib/screens/auth_screen.dart)): Login/signup forms with validation, password visibility toggles, animated neon backdrop. Calls mocked `AuthProvider.login/signup` and routes to onboarding or dashboard.
- Onboarding ([lib/screens/onboarding_screen.dart](lib/screens/onboarding_screen.dart)): Collects company, industry, description; runs a 1.5s fake delay, marks onboarding complete, and navigates to dashboard. Shares the animated grid background with Auth.
- Dashboard ([lib/screens/dashboard_screen.dart](lib/screens/dashboard_screen.dart)): Mesh gradient backdrop plus animated 3D globe; horizontal status ticker; **live news feed** via `ApiService.fetchNews`; floating nav shell is visual only (no navigation wiring).
- Auditor ([lib/screens/auditor_screen.dart](lib/screens/auditor_screen.dart)): Retro scanner bed with animated grid and moving laser; **tap to pick PDF/DOC/DOCX**, uploads to `analyze-document`, and shows red flags in a dialog; shows inline “uploading & analyzing” state.
- Deepfake ([lib/screens/deepfake_screen.dart](lib/screens/deepfake_screen.dart)): File-type tabs, animated drop zone (tap to pick media), CTA uploads to `analyze-media`, shows real `deepfake_score` verdict card; retains decoding overlay during upload.
- Reports ([lib/screens/report_screen.dart](lib/screens/report_screen.dart)): Static timeline of scan logs with threat/clean badges and file-type icons; search bar is decorative, no filtering/pagination.
- Settings ([lib/screens/settings_screen.dart](lib/screens/settings_screen.dart)): Glassmorphic profile card pulling email/company from `AuthProvider`; toggles/sliders are local state only; logout calls `AuthProvider.logout` then routes to Auth.

## Widgets and Visual System
- MeshGradientBackground: animated radial gradient with ambient orbs and noise overlay (used on Dashboard/Settings shells).
- GlobeVisualizer: custom painter for a rotating wireframe globe.
- GlassCard: frosted container with blur/gradient frame.
- ScanResultCard: verdict banner plus animated circular score and metric chips.
- Theme palette lives in [lib/app_theme.dart](lib/app_theme.dart): dark base, electric cyan and violet accents, neon red for errors.

## Known Limitations / Gaps
- Company/user IDs are stubbed when fetching news/reports; wire them from onboarding/auth state.
- Report download API exists in [lib/services/api_service.dart](lib/services/api_service.dart) but is not yet surfaced in UI.
- Dashboard feed lacks filters/pagination; reports list still static.
- Floating navigation is cosmetic and not wired to routing.

## Run It
```bash
flutter pub get
flutter run
```
Backend must be reachable at the base URLs above (emulator/simulator defaults). No extra env vars are required.

## Extension Ideas
- Add refresh/expiration handling for JWTs and wire company/user IDs through the UI.
- Surface PDF report download in UI and allow file save/share.
- Add filters/pagination for news and reports feeds.
- Wire floating nav to actual navigation; add tests around forms, routing, and providers.
