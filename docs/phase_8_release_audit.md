# Folio — Phase 8 Release Audit

## 1. Pre-flight Baseline
- **Flutter Version:** 3.47.5 (channel stable)
- **Dart Version:** 3.13.4
- **Code Health:** `flutter analyze` passes perfectly (0 issues).
- **Tests:** `flutter test` passes perfectly. All navigation, logic, and reader tests succeed.

## 2. Dependency Constraints & Blockers
- **Android Gradle Kotlin Compilation Bug:** 
  Building for Android on this environment triggers a known Windows/Kotlin incremental compilation bug: `this and base files have different roots...`. This occurs because the Flutter SDK/Pub cache is located on `C:\` while the project resides on `E:\`.
  - *Fix:* In a standard CI/CD environment or if project/pub-cache share the same disk drive, this will compile seamlessly. We added `kotlin.incremental=false` as an attempt to bypass it locally, but some plugin boundaries still fail.
- **Web Compatibility Blocker:**
  - `flutter build web` fails during `dart2js` compilation with FFI errors from `sqlite3-3.5.2` (`Error: Only JS interop members may be 'external'`).
  - *Root Cause:* Folio uses `drift.NativeDatabase` and native FFI bindings for SQLite and PDF extraction, which are intrinsically incompatible with the web environment without a WASM/JS interop fallback (like `sql.js`).
  - *Fix for the future:* Do not replace Drift, but rather inject `WebDatabase` conditionally for web targets if web support is desired later.

## 3. Local Data & Privacy Validations
- **Offline First Confirmed:** No analytics, crashlytics, or cloud syncing packages exist in `pubspec.yaml`.
- **Database Safety:** `AppDatabase` accurately persists to `ApplicationDocumentsDirectory`.
- **File Integrity:** Imported PDFs are copied securely to the app's local document directory. The original file remains untouched.

## 4. Intended Fixes & Next Steps
- Update `AndroidManifest.xml` label to properly capitalize "Folio". (Completed)
- Document safe signing processes, acknowledging the environment limitations preventing a clean local release APK build.
- Conclude Phase 8 with the final release readiness report.
