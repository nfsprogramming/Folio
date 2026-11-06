# Phase UI-1: Full UI/UX Recovery Audit

## Confirmed Issues & Findings

### 1. Dark-Only Appearance
**Cause:** The application's `MaterialApp` in `lib/app/app.dart` is hardcoded to `themeMode: ThemeMode.system`. There is no global state provider or logic listening to the user's theme selection. Because the Android emulator (and many modern devices) default to Dark Mode, the app inherits this globally and cannot be changed through the settings UI.
**Impacted Files:** `lib/app/app.dart`, `lib/features/settings/settings_screen.dart`.

### 2. Missing Splash & Onboarding
**Cause:** The `go_router` configuration in `lib/app/router.dart` sets `initialLocation: '/'` directly mapping to `HomeScreen`. There are no routes defined for `/splash` or `/onboarding`, nor is there a redirect logic block inspecting a first-launch preference (e.g. SharedPreferences) to redirect new users. The native Android splash screen (`android/app/src/main/res/drawable/launch_background.xml` and `values/styles.xml`) simply transitions directly into the Home screen.
**Impacted Files:** `lib/app/router.dart`, `lib/main.dart`.

### 3. Broken Settings & Interactions
**Cause:** The controls in `SettingsScreen` are purely decorative. For example, the Theme setting has an empty callback `onTap: () {}` and its subtitle is hardcoded to `'System default'`. None of the settings are wired up to a Riverpod provider to mutate or persist state.
**Impacted Files:** `lib/features/settings/settings_screen.dart`.

### 4. Liquid-Glass Navigation Defects
**Cause:** The `LiquidGlassAdaptiveArea` is used in `lib/core/widgets/scaffold_with_nav_bar.dart`, but the glass effect feels visually ineffective. The active-item indicator lacks the "liquid" continuous capsule animation; instead, it consists of individual `AnimatedContainer` widgets that simply fade in a faint background color. The items are spaced evenly but don't provide a premium floating silhouette. Furthermore, bottom padding (`100`) on `ListView`s prevents proper overlap/parallax behavior behind the navbar.
**Impacted Files:** `lib/core/widgets/scaffold_with_nav_bar.dart`, `lib/features/home/home_screen.dart`, `lib/features/library/presentation/library_screen.dart`.

### 5. MCP Tools Used
- `needmcp: discover-ui` (Searched for PDF/Reader/Editorial design DNAs).
- `needmcp: fetch-ui` (Fetched the `sage-manuscript` style tokens and successfully persisted them to `.needmcp/state.json`).

### 6. Test & Emulator Results
- `flutter analyze`: Passed with 0 issues.
- `flutter test`: Passed (19 tests passed).
- Emulator (`emulator-5554`) is connected and the app launches correctly (post-ProGuard fix), rendering the dark theme visually. Screenshots were captured using `adb shell screencap`.

### 7. Recommended First Implementation Phase
**Phase UI-2: Foundation & Navigation Rebuild**
1. **Routing & First Launch:** Implement a shared preferences check for first launch. Add `/splash` and `/onboarding` routes with redirect logic in `router.dart`.
2. **Stateful Settings:** Create a `SettingsProvider` (using Riverpod) to manage and persist `ThemeMode`. Bind this to `MaterialApp` and `SettingsScreen`.
3. **Glass Scaffold Overhaul:** Replace the ineffective floating navbar with a custom, meticulously crafted clipped blur container that features a continuous sliding active indicator (capsule).

---
*Generated via NeedMCP Audit Process*
