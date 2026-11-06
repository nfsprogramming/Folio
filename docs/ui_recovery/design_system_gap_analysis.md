# Design System Gap Analysis

## 1. Token Usage
- **Current State:** `AppColors` defines the correct Paper & Ink semantic tokens (`canvas`, `primaryInk`, `secondarySurface`, `mutedOliveAccent`, `cardSurface`).
- **Gap:** These tokens are forced into Material 3's `ColorScheme` inconsistently. `AppColors.canvas` (a light cream) is mapped to both `onPrimary` and `surface`, while `primaryInk` is mapped to `primary` and `onSurface`.
- **Recommendation:** Adopt the fetched "Sage Manuscript" MCP design style, which introduces nuanced editorial layering (cream, bone canvas, inset groups, and sage accents).

## 2. Typography
- **Current State:** Hardcoded to `Roboto` using `Typography.material2021()`.
- **Gap:** Fails to deliver the premium editorial feel.
- **Recommendation:** Integrate the "Sage Manuscript" typography:
  - Display/Headings: `Newsreader` (serif, tight tracking)
  - Body Prose: `Inter` (sans, 1.65 leading)
  - Monospace/Snippets: `Source Code Pro`

## 3. Surface Elevations & Radii
- **Current State:** Cards use 16px border radius, with basic shadows.
- **Gap:** "Sage Manuscript" demands small printed radii (2px to 8px) with pills reserved for badges.
- **Recommendation:** Refactor `BookCard` and `SettingsGroup` to use tighter radii and subtle hairlines (`#e5dcc8`) instead of heavy shadows.

## 4. Glassmorphism
- **Current State:** Basic opacity box (`color.withValues(alpha: 0.5)`) wrapped in `ClipRRect`.
- **Gap:** Real liquid glass requires `BackdropFilter` (or native plugin equivalent) to blur background pixels, coupled with a distinct lighting edge and shadow.
- **Recommendation:** Re-implement the floating navbar using `BackdropFilter` with `sigmaX: 16, sigmaY: 16` and a translucent white/dark fill depending on theme.
