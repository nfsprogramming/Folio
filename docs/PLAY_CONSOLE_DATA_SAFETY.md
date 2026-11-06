# Google Play Console Data Safety Form Guide

Based on the current architecture of Folio and the dependencies included (such as Google ML Kit for Text Recognition), here is how you should fill out the Data Safety section in the Google Play Console:

## 1. Data Collection and Security
- **Does your app collect or share any of the required user data types?** 
  - **No.**
  - *Reasoning:* Folio processes all PDFs and performs OCR (via Google ML Kit) entirely on the device. It does not upload, transmit, or share user documents, text, or personal information with any external servers.

- **Is all of the user data collected by your app encrypted in transit?**
  - **N/A** (Since no data is collected or transmitted).

- **Do you provide a way for users to request that their data be deleted?**
  - **N/A** (No data is stored off-device, so there is no data to delete on a server. Users can delete data by clearing app storage or uninstalling).

## 2. Permissions & Network Access
While Folio is designed to be an offline application, it includes the following permissions due to injected dependencies (specifically Google ML Kit):
- `android.permission.INTERNET`
- `android.permission.ACCESS_NETWORK_STATE`

**Why these are present:** 
Google ML Kit occasionally checks for model updates and downloads optional language models if configured to do so. It also reports basic telemetry (metrics about API usage) to Google. 
*Note:* This telemetry does **not** include user content, images, or extracted text.

### Data Types Declaration (If Prompted about ML Kit Telemetry)
If Google Play Console requires you to declare data types based on ML Kit's presence:
- **App Activity -> App interactions:**
  - Collected? Yes (by Google Play Services/ML Kit).
  - Shared? No.
  - Purpose: App functionality, Analytics (Google's internal metrics for ML Kit).
- **Device or other IDs:**
  - Collected? Yes (by Google ML Kit for telemetry/crash reporting).
  - Shared? No.
  - Purpose: App functionality, Analytics.

*Action Item for Developer:* When filling out the form, you can safely state that *your app* does not collect or share personal data, but acknowledge that ML Kit handles on-device processing and may collect standard diagnostic metrics.

## 3. Privacy Policy
Ensure that the URL to your Privacy Policy (based on `docs/PRIVACY_POLICY_DRAFT.md`) is correctly linked in the Play Console under **App Content -> Privacy Policy**.

---
*Drafted during Phase 26.*
