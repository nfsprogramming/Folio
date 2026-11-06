# Folio

<p align="center">
  <img src="assets/app_logo.png" alt="Folio Logo" width="128" height="128" />
</p>

<p align="center">
  <strong>A luxury offline-first PDF and book reader featuring authentic liquid glass UI and intelligent OCR reflow.</strong>
</p>

<p align="center">
  <a href="https://github.com/nfsprogramming/Folio/actions/workflows/build.yml"><img src="https://github.com/nfsprogramming/Folio/actions/workflows/build.yml/badge.svg" alt="Build & Test" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT" /></a>
  <a href="https://flutter.dev"><img src="https://img.shields.io/badge/Flutter-3.47.7-02569B?logo=flutter" alt="Flutter" /></a>
  <a href="https://dart.dev"><img src="https://img.shields.io/badge/Dart-3.13.5-0175C2?logo=dart" alt="Dart" /></a>
</p>

---

## Overview

Folio is an offline-first cross-platform reading application crafted with Flutter. Built with an editorial aesthetic and a modern liquid glass design language, Folio delivers an immersive reading experience for digital books and PDF documents. It bridges the gap between fixed-layout PDFs and comfortable digital reading by combining a high-fidelity native PDF canvas with on-device text reflow and optical character recognition (OCR).

![Folio App Preview](docs/ui_recovery/current_app_state.png)

---

## Features

- **Dual-Mode Reading Experience:**
  - **PDF Canvas Mode:** Precision document viewing powered by `pdfrx`, supporting smooth panning, pinch-to-zoom, and instant page jumps.
  - **Reflow Mode:** Clean, responsive typography layout with realistic page curl / flip animations powered by `turnable_page` and `page_flip_view`.
- **Intelligent On-Device OCR Pipeline:**
  - Local text recognition via `google_mlkit_text_recognition` for scanned books and image-heavy PDFs without external network requests.
  - Heuristic fallback logic that detects empty spans, whitespace, or corrupted text layers and automatically invokes OCR.
- **Authentic Liquid Glass UI:**
  - Real-time glassmorphism built with `liquid_glass_easy`, featuring specular highlights, refractive blur, and chromatic aberration.
  - Floating glass navigation bar, glass shelf tabs, and modal sheets.
  - First-class support for both Light and Dark themes.
- **Robust Offline-First Database:**
  - Structured storage with SQLite and `drift`, managing document metadata, bookmarks, reading progress, and extraction pipelines.
  - Instant state restoration across app restarts.
- **Home Hub & Shelf Management:**
  - Continue Reading widget with real-time percentage tracking.
  - Shelf organization (All, Reading, Completed, Favorites).
  - Search, sort, and book detail inspection.
- **Interactive Widgets & Notifications:**
  - Home widget preview card templates and custom notification simulation.

---

## Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | [Flutter](https://flutter.dev) (SDK ^3.13.4, tested on Flutter 3.47.7) |
| **Language** | [Dart](https://dart.dev) 3.13.5 |
| **State Management** | [Riverpod](https://riverpod.dev) (`flutter_riverpod`) |
| **Routing** | [GoRouter](https://pub.dev/packages/go_router) |
| **Local Database** | [Drift](https://drift.simonbinder.eu/) (`drift`, `drift_flutter`, `sqlite3`) |
| **PDF Rendering** | [pdfrx](https://pub.dev/packages/pdfrx) |
| **OCR Engine** | [Google ML Kit Text Recognition](https://pub.dev/packages/google_mlkit_text_recognition) |
| **UI & Glassmorphism** | [liquid_glass_easy](https://pub.dev/packages/liquid_glass_easy), [flutter_animate](https://pub.dev/packages/flutter_animate), [google_fonts](https://pub.dev/packages/google_fonts) |
| **Storage & Platform** | `file_picker`, `path_provider`, `shared_preferences` |

---

## Prerequisites

- **Flutter SDK:** Version `3.13.4` or higher (recommended: Flutter `3.47.x` stable).
- **Dart SDK:** Version `3.13.0` or higher.
- **Java Development Kit (JDK):** JDK 17 (required for Android Gradle builds).
- **Android SDK:** API 24 (Android 7.0) or higher, target SDK 34+.
- **Desktop/Platform Tools:** Visual Studio C++ toolchain for Windows, Xcode for macOS/iOS, or CMake/Clang for Linux.

---

## Installation & Setup

1. **Clone the repository:**
   ```bash
   git clone https://github.com/nfsprogramming/Folio.git
   cd Folio
   ```

2. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

3. **Generate code (Drift database schema & DAOs):**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

---

## Running the Application

Launch the development app on a connected device, emulator, or desktop target:

```bash
flutter run
```

To specify a target device:
```bash
# Android device / emulator
flutter run -d android

# Windows Desktop
flutter run -d windows

# Chrome (Web)
flutter run -d chrome
```

---

## Testing & Quality Assurance

Folio includes a comprehensive test suite covering database DAOs, extraction decision heuristics, document models, onboarding flows, and UI states.

```bash
# Run all unit and widget tests
flutter test

# Run static analysis
flutter analyze
```

---

## Building Releases

### Android APK
To compile a release APK:
```bash
flutter build apk --release
```
The output binary is located at:
`build/app/outputs/flutter-apk/app-release.apk`

### Android App Bundle (AAB)
To build an Android App Bundle for Google Play deployment:
```bash
flutter build appbundle --release
```
The output bundle is located at:
`build/app/outputs/bundle/release/app-release.aab`

> **Note:** If production signing keys are configured in `android/key.properties`, the build will be signed with the release keystore; otherwise, the build securely falls back to debug signing keys for local testing.

---

## Downloads & Releases

Pre-built binaries, release assets, and SHA-256 checksums are available on the [GitHub Releases](https://github.com/nfsprogramming/Folio/releases) page.

---

## Project Structure

```text
Folio/
├── android/               # Native Android runner, Gradle configurations, and ProGuard rules
├── assets/                # Application logo and icons
├── docs/                  # Architectural decisions, design prototypes, and QA audits
├── ios/                   # Native iOS runner and Xcode workspace
├── lib/
│   ├── app/               # App widget setup and GoRouter routing tables
│   ├── core/              # Database (Drift), storage services, theme, and shared widgets
│   │   ├── database/      # Tables, DAOs, and generated migrations
│   │   ├── theme/         # FolioTheme tokens, glass shaders, and theme providers
│   │   └── widgets/       # Book cards, glass nav bar, dialogs, banners
│   ├── features/          # Feature domains
│   │   ├── favorites/     # Saved and favorite books collection
│   │   ├── home/          # Main dashboard, continue reading, reading stats
│   │   ├── library/       # Reader screen, PDF engine, OCR extraction pipelines
│   │   ├── onboarding/    # Interactive walkthrough and first-run screens
│   │   ├── settings/      # Settings, widget previews, and licenses
│   │   └── splash/        # Splash screen and initialization router
│   └── main.dart          # Application entrypoint
├── test/                  # Unit and widget tests
└── pubspec.yaml           # Dependencies and asset registrations
```

---

## Known Limitations

- **On-Device OCR Platform Support:** Optical character recognition via Google ML Kit is active on Android and iOS devices. On desktop/web targets, native text extraction operates directly while OCR is gracefully bypassed.
- **Liquid Glass GPU Acceleration:** Authentic glass shader effects require Vulkan or OpenGL ES 3.0+ hardware acceleration; on low-spec emulators with software rendering, shaders fall back gracefully to translucent overlays.

---

## Contributing

Contributions, bug reports, and suggestions are welcome. Please open an issue or submit a pull request following standard Flutter conventions and passing all `flutter analyze` and `flutter test` checks.

---

## License

This project is licensed under the [MIT License](LICENSE).
