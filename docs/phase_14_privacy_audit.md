# Folio — Phase 14: Evidence-Based Privacy and Offline Audit

## Overview
This audit examines Folio's actual implementation, dependencies, and compiled manifest to provide a factual, evidence-based assessment of its privacy and data collection behavior.

## Privacy Inventory

| Area | Evidence found | Network/data implications | Confidence |
|---|---|---|---|
| **App Internet Permission** | `AndroidManifest.xml` lacks `<uses-permission android:name="android.permission.INTERNET" />`. | The app sandbox natively rejects direct outgoing HTTP/socket connections. | Verified from code |
| **PDF Document Storage** | `FileStorageService` copies PDFs to the app's sandboxed local application documents directory. | No document is exposed to external storage or uploaded by the app code. | Verified from code |
| **Third-Party Telemetry/Ads** | `pubspec.yaml` contains no analytics, crash reporting (e.g., Firebase Crashlytics), or advertising SDKs. | No app-level telemetry or usage data collection exists. | Verified from code |
| **OCR (Text Extraction)** | `google_mlkit_text_recognition` plugin executes ML inference directly on the device hardware. | Text extraction runs locally; document contents are not sent to a cloud vision API. | Verified from code |
| **OCR Model Downloads** | Google ML Kit relies on Google Play Services for non-Latin script models (e.g., Devanagari, Tamil). | Play Services may initiate a silent, OS-level network download of the model when requested on first use. This occurs outside Folio's sandbox and requires OS network access. | Requires runtime verification |

## Findings & Caveats
- **Zero App-Level Telemetry:** Folio explicitly collects zero user data.
- **Offline ML Kit Constraints:** While the ML Kit engine executes locally, the lack of an app-level `INTERNET` permission does NOT prevent Google Play Services from performing network downloads for missing script models. True air-gapped devices may experience graceful OCR failures for unsupported scripts until a network connection permits Play Services to fetch the model.
- **Tamil / Non-Latin Support:** Tamil OCR support cannot be claimed as "fully working offline" without physical device verification of the initial Play Services model download and inference accuracy.
