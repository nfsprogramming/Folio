# Interaction & Routing Audit

## 1. Global Routing
- **Status:** Functional for primary tabs, but missing crucial lifecycle routes.
- **Defect:** No persistence logic in `go_router` to determine if a user has completed onboarding.
- **Defect:** Back navigation inside Reader works correctly to return to Library/Home.

## 2. Bottom Navigation
- **Status:** Functional routing.
- **Defect:** The active item transition is a basic fade/scale. It does not match the "liquid glass" premium specification. The indicator does not smoothly glide between items.

## 3. Empty States & Import
- **Status:** Functional.
- **Defect:** Tapping "Import PDF" correctly triggers the file picker (verified via tests), but visual feedback during import (loading state/progress) is rudimentary.

## 4. Settings Toggles
- **Status:** Broken.
- **Defect:** All callbacks in `SettingsScreen` are empty `() {}`. The UI state does not reflect real application state.

## 5. Reader Modes
- **Status:** Functional core, but missing presentation toggles.
- **Defect:** Switching between Original and Reflow mode relies on a floating action button or app bar icon, but setting Reader typography or theme inside Reflow mode lacks an interactive sheet.

## 6. Motion & Quality
- **Status:** Average.
- **Defect:** Transitions between tabs use standard GoRouter `IndexedStack` instant swaps.
- **Recommendation:** Implement `FadeTransition` or `SharedAxisTransition` for tab switching and screen pushes. Target 250ms cubic curves.
