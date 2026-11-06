# Folio — Phase 12: Production Signing & Release Configuration Report

## 1. Existing vs. Updated Signing Behavior
- **Previous Behavior:** Running `flutter build apk --release` without `key.properties` silently fell back to building with the debug keystore, which poses a risk of incorrectly labeling a debug artifact as a production release.
- **Updated Behavior:** I implemented an explicit signing safeguard in `android/app/build.gradle.kts`. Local development release builds (e.g., `flutter build apk --release`) continue to safely fallback to the debug keystore for testing. However, a strict production release now requires the environment variable `REQUIRE_PRODUCTION_SIGNING="true"`. If `key.properties` is missing under this flag, the build will explicitly fail rather than silently producing a debug-signed artifact.

## 2. Security Safeguards & `.gitignore`
- **Verified:** `key.properties` is already in `.gitignore`.
- **Added:** `*.jks` has been appended to `.gitignore` to guarantee that no generated keystore files (such as `upload-keystore.jks`) are ever accidentally committed or pushed to a remote repository.

## 3. Verified Build Results
- **Normal Release Build:** `flutter build appbundle --release` succeeded (Generated 79.6MB AAB signed with debug key).
- **Strict Production Build:** `$env:REQUIRE_PRODUCTION_SIGNING="true"; flutter build appbundle --release` correctly **FAILED** with the expected error: `Production signing is required (REQUIRE_PRODUCTION_SIGNING=true) but key.properties is missing.`

## 4. Keystore Generation & Configuration Instructions
*Note: Do not execute these steps on an unsecured machine. Store passwords safely.*

**Step 1: Generate the Upload Keystore**
Run the following in Windows PowerShell (Ensure `keytool` from your JDK is in your PATH):
```powershell
keytool -genkey -v -keystore e:\Folio\android\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
*You will be prompted to enter a keystore password and answer certificate identity questions.*

**Step 2: Configure `key.properties`**
Create `e:\Folio\android\key.properties` containing the following (replace `<password>` with your chosen passwords):
```properties
storePassword=<password>
keyPassword=<password>
keyAlias=upload
storeFile=upload-keystore.jks
```

**Step 3: Build the Production AAB**
```powershell
$env:REQUIRE_PRODUCTION_SIGNING="true"; flutter build appbundle --release
```

**Step 4: Inspect the Certificate Signature**
Once the AAB is generated, verify its signatures before uploading to the Play Store:
```powershell
apksigner verify --print-certs build\app\outputs\bundle\release\app-release.aab
```

## 5. Artifact & Credential Status
- **Were production credentials supplied?** No.
- **Does a production-signed artifact exist?** No. The release artifacts generated thus far are strictly debug-signed.

## 6. CI Configuration
- The `.github/workflows/build.yml` file is configured for standard CI tests. It does not set `REQUIRE_PRODUCTION_SIGNING=true` and therefore does not require or leak production secrets for ordinary pull-request verification. 

## 7. Remaining Blockers
- **Physical Device QA:** Manual end-to-end interactive testing by a human on a physical Android device remains pending.
- **Keystore Setup:** A human engineer must generate the production keystore and populate `key.properties`.

**Status:** Signing safeguards verified; production key not yet configured
