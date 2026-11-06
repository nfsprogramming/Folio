# Folio — Phase 23: Production Signing & Artifact Verification Report

## 1. Audit Before Changes
I inspected the current signing architecture:
- `android/app/build.gradle.kts`: Includes strict logic verifying the presence of `key.properties` and external keystore files. It strictly checks that when `REQUIRE_PRODUCTION_SIGNING="true"`, the build must fail if `key.properties` or `storeFile` is missing.
- `.gitignore`: Includes `key.properties` and `*.jks`, ensuring secrets will not be accidentally committed to source control.
- The `key.properties` file and external keystore do not currently exist in the repository (or anywhere else mapped to `rootProject.file("key.properties")`).

## 2. Protecting the Upload Key
A production upload keystore currently **does not exist**.
In accordance with non-negotiable rules, I have **not** generated one automatically. To securely generate it when ready, execute the following command in a safe location outside of the repository (or in the root but strictly ignored by git):

```bash
# Generate the keystore (e.g. in your home directory or secure external drive)
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Then create a `key.properties` file inside `android/` containing the exact credentials:
```properties
storePassword=<your-store-password>
keyPassword=<your-key-password>
keyAlias=upload
storeFile=../upload-keystore.jks
```

*Reminder: Never commit `upload-keystore.jks` or `key.properties` to version control.*

## 3. Verifying Strict Signing Behavior
I executed a build using strict production mode to guarantee that a production build will not silently fall back to debug signing when credentials are missing:

```powershell
$env:REQUIRE_PRODUCTION_SIGNING="true"; flutter build appbundle
```
**Result:** The build safely failed exactly as configured:
```text
FAILURE: Build failed with an exception.
...
* What went wrong:
Production signing is required (REQUIRE_PRODUCTION_SIGNING=true) but key.properties is missing.
```
This confirms that the strict-signing safeguard is fully functional.

I also verified that the fallback to debug signing works perfectly for local debug builds when `REQUIRE_PRODUCTION_SIGNING` is not forced:
```bash
flutter build appbundle
```
**Result:** Successfully built `build\app\outputs\bundle\release\app-release.aab (79.6MB)` using the debug keystore.

## 4. Build and Verify
Since valid production credentials are NOT available, a production-signed artifact was intentionally **not** produced, and signature verification with `jarsigner` and `keytool` could not be run on a production artifact.

## Final Status
**Signing safeguards verified; production credentials still pending**

The safeguards are in place and successfully prevent accidental, unsigned, or debug-signed artifacts from being disguised as production artifacts. We await explicit approval and local creation of the upload keystore to complete the process.
