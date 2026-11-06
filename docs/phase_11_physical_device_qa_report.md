# Folio — Phase 11: Physical Android Device QA Report

## 1. Device Availability & Prepared Commands
- **Check Command:** `adb devices -l` returned an empty list. No physical device is attached.
- **Result:** Physical-device interaction tests are blocked. 

**Device Preparation Steps (For the human engineer):**
If you have an Android device, follow these steps to connect and test:
1. Enable **Developer Options** (Tap 'Build Number' 7 times in Settings).
2. Enable **USB Debugging** within Developer Options.
3. Connect the phone via USB.
4. Accept the RSA key authorization prompt on the phone screen.
5. In Windows PowerShell, verify the connection: `adb devices -l`.
6. Once listed as `device`, install the app: `flutter run --release -d <your-device-id>`.

## 2. Blocked QA Tests
Because no device is attached, the following tests could not be executed:
- App installation and startup on hardware.
- Real-world navigation (Home, Library, Favorite, Settings).
- Real-world PDF import (digital & scanned) and parsing performance.
- True offline OCR execution (ML Kit initialization and model download require native hardware execution).
- Verification of reading position persistence across app force-closes.

## 3. OCR and Offline Behavior Analysis
- **Model Availability:** `google_mlkit_text_recognition` relies on Google Play Services. For languages outside the base Latin model (e.g., Devanagari, Tamil), Play Services typically downloads the module silently on first use. If the device is entirely offline during the very first run, OCR for those extended scripts will likely fail gracefully until connectivity is temporarily restored for the model download.
- **Privacy:** As established in Phase 10B, Folio requests no explicit `INTERNET` permission, reinforcing its local-first constraints. However, OS-level dependencies (like ML Kit model downloads via Play Services) may still trigger OS-managed network requests entirely outside Folio's sandbox.

## 4. Automated Regression Checks
Automated unit and integration checks were re-run to ensure the codebase remains stable:
- `flutter analyze` — **Passed** (0 issues found).
- `flutter test` — **Passed** (All tests passed, verifying logic for App launch, navigation shell, and `ReaderScreen` mode toggles).

## 5. Remaining Production Blockers
- **Strictly Pending:** Physical device interactive GUI testing by a human QA engineer.
- **Strictly Pending:** Final production keystore generation (`key.properties`) for Play Store distribution.

**Status:** Device unavailable; automated checks passed
