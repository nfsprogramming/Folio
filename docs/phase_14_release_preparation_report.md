# Folio — Phase 14: Release Preparation, Branding & Privacy Verification Report

## 1. Files Inspected and Changed
**Inspected:**
- `pubspec.yaml`
- `android/app/build.gradle.kts`
- `android/app/src/main/AndroidManifest.xml`
- `.gitignore`
- `docs/RELEASE_CHECKLIST.md`

**Changed / Added:**
- `pubspec.yaml` (Added `image` and `flutter_launcher_icons` dev dependencies).
- `scripts/generate_icon.dart` (Created geometric, Paper & Ink-themed icon generation script).
- `assets/icon.png` (Generated base icon).
- `android/app/src/main/res/mipmap-*` (Generated launcher icons via `flutter_launcher_icons`).
- `.gitignore` (Verified and corrected UTF-16 encoding errors from previous phase).
- `docs/phase_14_privacy_audit.md` (Created).
- `docs/PRIVACY_POLICY_DRAFT.md` (Created).
- `docs/RELEASE_CHECKLIST.md` (Updated).

## 2. Branding and Metadata Verification
- **App Name:** Verified as `Folio` in `AndroidManifest.xml`.
- **Application ID:** Verified as `com.folio.reader.folio`.
- **Version Metadata:** Verified current version is `1.0.0+1` in `pubspec.yaml`. Added instructions to increment major/minor + build number for future releases.
- **Launcher Icon:** The default Flutter launcher icon was replaced. Created `scripts/generate_icon.dart` utilizing `package:image` (pure Dart, no external binaries required) to programmatically generate an elegant `assets/icon.png` matching the Paper & Ink design motif (Canvas `#F7F4ED`, Ink `#292820`, Olive `#817D68`). Applied across Android resolutions using `flutter_launcher_icons`.

## 3. Privacy Findings and Evidence
- **Internet Permission:** Verified ABSENT in `AndroidManifest.xml`. Folio natively cannot establish direct internet connections.
- **Data Collection:** Zero app-level telemetry, crash reporting, or analytics frameworks exist in the source or dependencies.
- **ML Kit OCR:** Runs local inference. However, Google Play Services dictates the download of non-Latin language models (e.g., Devanagari, Tamil) via OS-level network access on first use.
- **Evidence:** See `docs/phase_14_privacy_audit.md` for the full, verified inventory.

## 4. Git / Secret Hygiene Findings
- **Repository Status:** Ran `git status`. The directory is *not* a Git repository (`fatal: not a git repository`).
- **Initialization Plan:** Included in `RELEASE_CHECKLIST.md`. Initialization must be performed manually.
- **Secret Hygiene:** `key.properties` and `*.jks` are strictly excluded in `.gitignore`. No passwords or secrets are hardcoded in the Gradle configuration or committed to the filesystem.

## 5. Validation and Command Outcomes
- **Static Analysis:** `flutter analyze` completed. 1 issue found in `scripts/generate_icon.dart` (using `print` in a development script, which is acceptable). 0 issues in production code.
- **Tests:** `flutter test` completed successfully (9 passing tests covering app launch, shell navigation, and document node serialization).
- **Signing Safeguards Test:** Executed `$env:REQUIRE_PRODUCTION_SIGNING="true"; flutter build apk --release`.
  - **Outcome:** FAILED (Intended Behavior).
  - **Error Output:** `Production signing is required (REQUIRE_PRODUCTION_SIGNING=true) but key.properties is missing.`
  - **Conclusion:** Strict production signing safeguard is functional.

## 6. Artifact Paths
- No release artifacts (`.apk`/`.aab`) were produced during this phase because production signing credentials remain ungenerated and the strict signing safeguard correctly blocked the build.

## 7. Remaining Blockers
- **Physical Device QA:** Manual GUI testing for OCR, large PDFs, error states, and reading positions must be performed on real hardware (Test Matrix outlined in `RELEASE_CHECKLIST.md`).
- **Production Keystore:** Generation of the production keystore and `key.properties` file remains strictly pending execution by a human engineer.
- **App Distribution Assets:** A privacy policy must be hosted publicly, and the Google Play Console Data Safety form must be completed.

## 8. Final Status
**Status:** Release preparation improved; device QA and production signing pending.
