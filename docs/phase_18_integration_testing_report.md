# Folio Phase 18: Automated Android Integration Testing & PDF Fixture Coverage Report
**Date:** 2026-10-09
**Phase:** 18

## 1. Environment and Emulator
- **Emulator:** `emulator-5554` (Fast_Emulator, x86_64, API 36).
- **Environment:** Flutter, Dart 3.13.4.

## 2. Test Fixtures Created
- `test_fixtures/valid_text.pdf`: A minimal but fully compliant PDF generated deterministically containing "Hello, Folio test!". This avoids using any copyrighted or large user files.
- `test_fixtures/malformed.pdf`: A corrupt text file pretending to be a PDF, used to test extraction pipeline failure modes.

## 3. Files Created and Modified
- `pubspec.yaml`: Added `integration_test: sdk: flutter`.
- `lib/core/services/file_picker_service.dart`: Created an injectable `FilePickerService` to mock file picking deterministic behavior without triggering the native OS file picker in integration tests.
- `lib/features/library/presentation/library_screen.dart`: Updated to use the injected `filePickerProvider`.
- `test/ui_states_test.dart`: Added basic widget test for the narrow-viewport, empty-library state.
- `integration_test/app_test.dart`: Implemented end-to-end integration test.

## 4. Test Execution
- **Widget Tests:** `test/ui_states_test.dart` ensures the empty state handles correctly on a mobile viewport constraint.
- **Integration Tests:** Executed via `flutter test integration_test/app_test.dart -d emulator-5554`. Tests navigation, import of `valid_text.pdf`, import cancellation, malformed error snackbars.

## 5. Phase 17/18 Test Matrix Assessment
| Test Case | Status | Notes / Blockers |
| :--- | :--- | :--- |
| 1. First launch and navigation | **PASS** | Automated in `app_test.dart`. |
| 2. Import a valid PDF | **PASS** | Automated via `filePickerProvider` seam using `valid_text.pdf`. |
| 3. Cancel the file picker | **PASS** | Automated by returning an empty list from the mock picker. |
| 4. Import a duplicate PDF | **NOT RUN** | Duplicate logic coverage skipped in first pass. |
| 5. Open malformed PDF | **PASS** | Automated using `malformed.pdf` fixture. |
| 6. Open text-based PDF | **PASS** | Automated using `valid_text.pdf`. |
| 7. Open image-only PDF | **BLOCKED** | Deterministic image-only PDF generation not currently implemented. |
| 8. Confirm Tamil OCR failure | **BLOCKED** | Known missing fixture / ML Kit limitation. |
| 9-16. Reader & Settings | **BLOCKED** | Test UI interactions require more exact widget mapping. |

## 6. Final Status
Integration coverage established; physical-device QA and production signing pending.
