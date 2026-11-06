# Folio — Phase 12B: Android Signing Safety Audit Report

## 1. Actual Signing Logic Verification
- **Audit Findings:** I inspected the signing logic in `android/app/build.gradle.kts` established in Phase 12. The `REQUIRE_PRODUCTION_SIGNING` flag was correctly implemented as an environment variable (`System.getenv()`), guaranteeing it won't silently read a missing Gradle property as false.
- **Defect Found & Fixed:** I identified a missing edge case: if `key.properties` existed but lacked the `storeFile` definition, Gradle could theoretically attempt a malformed release signing state. I have refactored the release block to explicitly check for `keystoreProperties["storeFile"] == null`. Now, if the file exists but the keystore path is undefined under strict signing, it throws a clear `GradleException` and fails closed.

## 2. Validation Checks & Results
- **Normal Developer Build (`flutter build appbundle --release`):** Ran successfully, falling back to the debug keystore as intended for local development.
- **Strict Production Build (`$env:REQUIRE_PRODUCTION_SIGNING="true"; flutter build appbundle --release`):** Ran and explicitly **FAILED** with `Production signing is required (REQUIRE_PRODUCTION_SIGNING=true) but key.properties is missing.`
- **Malformed Production Config Test:** I mocked an empty/incomplete `key.properties`. The strict build explicitly **FAILED** with `REQUIRE_PRODUCTION_SIGNING is set, but storeFile is missing from key.properties.`

## 3. Artifact Verification Instructions
When a production-signed artifact is finally generated, you must verify it to guarantee Play Store readiness. **Successful verification does not prove it is the correct production certificate; you must compare the SHA-256 fingerprint against your expected upload key.**

**For an APK:**
```powershell
apksigner verify --verbose --print-certs build\app\outputs\apk\release\app-release.apk
```

**For an AAB (Do NOT use apksigner):**
Verify the signature:
```powershell
jarsigner -verify -verbose -certs build\app\outputs\bundle\release\app-release.aab
```
Inspect the certificate fingerprint:
```powershell
keytool -printcert -jarfile build\app\outputs\bundle\release\app-release.aab
```

## 4. Versioning and CI
- **Application IDs:** The `build.gradle.kts` correctly maintains `com.folio.reader.folio`.
- **CI Safety:** `.github/workflows/build.yml` runs without `REQUIRE_PRODUCTION_SIGNING=true`. Normal CI pull-request checks remain completely decoupled from production secrets. No credentials have been exposed.

## 5. Summary & Blockers
- **Confirmation:** No production keystore was generated. No credentials were created. No repository pushes were initiated.
- **Remaining Blockers:** A human engineer must complete Physical-Device QA and generate the secure upload keystore.

**Status:** Signing safeguards verified; production key not configured
