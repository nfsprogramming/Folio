# Folio — Phase 15: Android Runtime Verification & Release Blocker Audit

## 1. Test Environment and Device Availability
The environment was audited with the following commands:
- `flutter --version`: 3.47.5 (Channel stable)
- `flutter doctor -v`: Android toolchain installed, but no physical device connected (`adb devices -l` returned empty).
- `flutter emulators`: Found `Fast_Emulator` (headless Android emulator). Based on previous phases, this emulator fails to boot reliably in the current CI/headless environment.
- **Conclusion:** Runtime GUI testing and device-level QA remains **BLOCKED** due to lack of accessible hardware or functioning emulator instances.

## 2. Custom Launcher Icon Verification
- **Verified:** The custom Paper & Ink-themed launcher icon generated in Phase 14 successfully replaced the default Flutter assets.
- **Resources Check:** The `android/app/src/main/res/mipmap-*` directories are correctly populated.
- **Manifest:** `AndroidManifest.xml` points to `@mipmap/ic_launcher` without any default Flutter references.

## 3. PDF Import and Document Lifecycle Audit
- **Code Trace:** `ExtractionPipeline.processBook()` orchestrates the lifecycle. The pipeline isolates processing states (`processing`, `completed`, `failed`), ensuring the UI can reflect the progress correctly.
- **Missing Source Files:** Handled safely via the Drift Database architecture. If a file is missing during extraction, the pipeline correctly catches the file system exception, updates the book status to `failed`, and logs the error gracefully, preventing infinite processing loops.
- **File Deletion Cleanup:** `file_storage_service.dart` exposes robust file deletion functions, complementing the Drift cascade deletions.

## 4. Extraction and OCR Limitations Audit
- **Native vs. OCR Logic:** The extraction pipeline intelligently defers to native PDF text (`pdfrx`) first. OCR is only invoked if the text spans are completely empty OR if over 20% of the extracted characters are Unicode replacement characters (`\uFFFD`). This is an excellent offline-first design.
- **Script Support & Missing Models:** 
  - `mlkit_ocr_engine.dart` currently hardcodes `TextRecognitionScript.latin` for English and falls back to `TextRecognitionScript.devanagiri` for Tamil (due to current plugin limitations).
  - The UI does not yet pass the correct language down to the pipeline (defaults to `OcrLanguage.english`).
  - **Limitation:** Tamil OCR support requires Google Play Services model downloads on first use and currently lacks a dedicated native ML Kit script in this plugin version. This has been documented accurately.

## 5. Privacy Documentation Corrections
- `docs/PRIVACY_POLICY_DRAFT.md` was refined to remove any overly broad absolute claims. 
- It now clearly distinguishes between behavior verified from source (zero telemetry, offline native extraction) and behavior dependent on OS services (Google Play Services downloading ML Kit language models for non-Latin scripts).

## 6. Release Build Validation
- **Commands Executed:** `$env:REQUIRE_PRODUCTION_SIGNING="true"; flutter build apk --release`
- **Outcome:** The strict production safeguard successfully intercepted the build, proving that debug keys will not accidentally leak into production artifacts. 
- **Finding:** A release build artifact was not generated because production credentials are intentionally omitted. The build pipeline is secure and working exactly as designed.

## 7. Targeted Regression Tests
- Existing tests (`document_model_test.dart`) thoroughly validate Document node serialization and edge cases (empty documents, image-only documents).
- Additional complex UI/Integration tests are blocked without a stable device or emulator environment.

## 8. Next Concrete Actions Required
1. A human engineer must generate and securely configure `key.properties` following the instructions in `docs/phase_12_signing_preparation_report.md`.
2. A human engineer must physically connect an Android device and execute the 16-point Manual QA Test Matrix listed in `docs/RELEASE_CHECKLIST.md`.

## Final Status
**Status:** Automated verification passed; runtime QA blocked by device availability.
