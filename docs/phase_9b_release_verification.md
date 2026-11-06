# Folio — Phase 9B Release Verification

## 1. Verified Facts vs. Claims
- **Artifact Existence & Sizes:** The `app-release.apk` and `app-release.aab` physically exist in the correct output directories (`build/app/outputs/...`). The APK is 104.9 MB (109,954,564 bytes) and the AAB is 79.6 MB (83,492,559 bytes).
- **Toolchain Compatibility:** The local Flutter SDK was 3.47.5, but the CI workflow requested `3.19.x`. This was a real discrepancy. It has been corrected to `3.47.x` in `.github/workflows/build.yml`.
- **Signing Status:** Because no `key.properties` file was supplied, the release artifacts were successfully signed with the **debug** keystore. This is the documented safe fallback behavior.

## 2. Production Signing Safety Audit
- The `android/app/build.gradle.kts` configuration safely reads `key.properties` if present, without hardcoded secrets.
- **Problem Found & Fixed:** `key.properties` was NOT listed in `.gitignore`. I have appended it to `.gitignore` to guarantee a production keystore config is never accidentally committed to version control.
- Missing credentials cleanly fallback to a debug key to allow local development/testing of `--release` profiles.

## 3. GitHub Actions Audit
- **Status:** The CI workflow is fully configured in `.github/workflows/build.yml`.
- **Remote Run Result:** The workflow has **not** actually run because the project is not currently pushed to a remote GitHub repository (`git status` indicates `.git` does not exist locally). The remote CI execution is strictly pending pushing the repository.

## 4. APK Size Investigation
- The APK (104.9 MB) is a "fat" universal APK containing binaries for multiple ABIs (arm64-v8a, armeabi-v7a, x86_64).
- The AAB (79.6 MB) allows the Play Store to deliver significantly smaller, ABI-specific APKs directly to users.
- No product features (e.g. OCR) were stripped to manipulate sizes; Play Store delivery automatically solves the distribution size concern.

## 5. Runtime Verification
- The local environment lacks an Android emulator or physical device. Consequently, physical runtime tests (app launch, PDF import, OCR, Reader UI) were not performed in this session. However, the regression test suite (`flutter test`) verified UI logic and model integrity passes completely.

## 6. Execution Commands & Results
- `flutter analyze` - Ran perfectly (0 issues).
- `flutter test` - Ran perfectly (all tests passed).
- `flutter build apk --release` - Exited with code 0 (104.9 MB artifact).
- `flutter build appbundle --release` - Exited with code 0 (79.6 MB artifact).

## 7. Remaining Blockers
- **Physical Device QA:** A mandatory step before actual shipment.
- **Production Keystore Generation:** Must be created locally and configured via `key.properties` for the final production signature.
- **GitHub Repository Push:** Necessary to trigger and validate the configured remote CI pipeline.

**Status:** Verification passed; production signing still pending
