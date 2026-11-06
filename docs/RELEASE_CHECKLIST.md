# Folio Release Checklist

## 1. Automated Verification
- [x] **Static analysis and automated tests:** Static analysis (`flutter analyze`), unit tests, and comprehensive widget state tests (`flutter test`) verified. **Status: PASS**
- [x] **Android integration tests:** End-to-end user workflows verified on `emulator-5554` via `flutter test integration_test/app_test.dart`. **Status: PASS**

## 2. Manual & Physical QA
- [ ] **Physical-device QA:** Manual GUI testing on real hardware for OCR features, reader mode switching, and camera behavior. **Status: BLOCKED** (Automated regression passed, but no physical device is attached for testing).

## 3. Data Lifecycle & Limitations
- [x] **Original PDF preservation:** The original PDF is copied to internal storage. **Status: PASS** (Verified by test and inferred from source).
- [ ] **Managed-file cleanup on deletion:** The internal PDF copy must be deleted. **Status: NOT VERIFIED** (Document deletion has no user-facing UI).
- [ ] **Derived document cleanup:** Database records must be removed on deletion. **Status: NOT VERIFIED** (Document deletion has no user-facing UI).
- [ ] **Reader progress persistence:** Saving and restoring the reading position across app restarts. **Status: NOT VERIFIED** (No integration test currently demonstrates this).
- [x] **Missing-source and malformed-PDF error handling:** App handles missing or invalid PDFs gracefully. **Status: PASS** (Verified by test).
- [x] **PDF/OCR limitations:** Tamil OCR is completely unsupported by the current ML Kit integration, though existing native PDF text in Tamil may still be readable. **Status: PASS** (Verified via source code inspection; explicitly documented).

## 4. Security & Privacy
- [x] **Privacy and offline claims:** The application source code lacks telemetry and explicitly offline. However, the compiled final application merges `INTERNET` and `ACCESS_NETWORK_STATE` permissions due to Google Play Services / ML Kit dependencies downloading models silently. **Status: PASS** (Verified via merged manifest audit; documented in Privacy Policy).
- [ ] **Store listing and privacy policy publication:** Privacy policy drafted with accurate evidence-backed claims. **Status: PENDING HOSTING**. Play Console Data Safety form pending.
- [ ] **Production signing and artifact verification:** Secure upload keystore creation and Gradle production configuration required. **Status: BLOCKED** (`key.properties` missing; strict-signing safeguard is actively blocking unsigned release builds).

## 5. Final Release Decision
- **Status:** `Release blocked; production signing or required verification is incomplete`
