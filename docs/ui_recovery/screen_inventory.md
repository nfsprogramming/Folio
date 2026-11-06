# Screen-by-Screen Inventory & Visual Audit

## 1. Native Launch Experience & Splash
- **Files:** `android/app/src/main/res/drawable/launch_background.xml` (Native), No Flutter splash screen exists.
- **Defects:** Hard cut from Android launch background to Home screen. No branded animation or initialization sequence.
- **Recommendations:** Implement a short Flutter splash screen (`/splash`) that pre-loads dependencies (database, preferences) smoothly before navigating.

## 2. Onboarding
- **Files:** N/A (Missing)
- **Defects:** Entirely missing. Users are dropped immediately into Home.
- **Recommendations:** Build a 3-step carousel onboarding introducing Folio's offline nature, Paper & Ink aesthetics, and Library management.

## 3. Home Screen
- **Files:** `lib/features/home/home_screen.dart`
- **Defects:** 
  - Time-based greeting is basic text.
  - ListView bottom padding (`100`) creates an artificial gap rather than allowing content to scroll naturally beneath the glass navbar.
- **Recommendations:** Enhance typography using Sage Manuscript tokens. Fix bottom padding using `SliverPadding` or `SafeArea(bottom: false)`.

## 4. Library Screen
- **Files:** `lib/features/library/presentation/library_screen.dart`
- **Defects:** 
  - Empty state is functional but lacks premium illustration or typography.
  - Same scrolling pad issue as Home.
- **Recommendations:** Introduce premium empty states. 

## 5. Favorites Screen
- **Files:** `lib/features/favorites/favorites_screen.dart`
- **Defects:** Identical issues to Library.

## 6. Settings Screen
- **Files:** `lib/features/settings/settings_screen.dart`
- **Defects:** 
  - All interactive elements are decorative.
  - Tapping "Theme", "Privacy Policy", or "About Folio" does nothing.
- **Recommendations:** Wire settings to a Riverpod provider. Add explicit dialogs or bottom sheets for selection.

## 7. Reader Screens (Original & Reflow)
- **Files:** `lib/features/library/presentation/reader_screen.dart`
- **Defects:**
  - Reader needs to respect distinct themes (Classic, Sepia, Sage, Dark, AMOLED, Mist) separately from the system theme. Currently it inherits global theme colors poorly.
- **Recommendations:** Separate Reader theme management from App theme management.

## Implementation Order
1. Native Splash & Flutter Splash + Initialization Provider.
2. Onboarding Carousel & First-launch routing.
3. Global Settings & Theme Provider (fixing the dark-only issue).
4. Liquid-Glass Navigation Bar overhaul.
5. Content screen refinements (typography, empty states).
