# GitHub Actions: Secrets and Variables neccessary for faslane deployment

Configure these in your repo: **Settings → Secrets and variables → Actions**.

Use **Secrets** for sensitive values; use **Variables** for non-sensitive identifiers.

---

## iOS (Match + App Store Connect)

| Name | Type | Used by | Description |
|------|------|---------|-------------|
| `MATCH_DEPLOY_KEY` | Secret | deploy-with-fastlane, ios-setup, ios-release | Private SSH key that has read (and for setup, write) access to the certificates repo. Used by `webfactory/ssh-agent`. |
| `MATCH_PASSWORD` | Secret | deploy-with-fastlane, ios-setup, ios-release | Password for the Match-encrypted certs/profiles in the repo. |
| `ASC_KEY_ID` | Secret | deploy-with-fastlane, ios-setup, ios-release | App Store Connect API key ID. |
| `ASC_ISSUER_ID` | Secret | deploy-with-fastlane, ios-setup, ios-release | App Store Connect issuer ID. |
| `ASC_KEY_P8_BASE64` | Secret | deploy-with-fastlane, ios-setup, ios-release | App Store Connect API private key (.p8) content, **base64-encoded**. |
| `APP_BUNDLE_ID` | Variable | deploy-with-fastlane, ios-release (prod) | Production iOS bundle ID, e.g. `com.whilesmart.trakli`. |
| `CREDENTIAL_FILE_CONTENT` | Secret | ios-setup, ios-release | Same as Android: Firebase/service account JSON **raw string**. Written to `service_credentials_content.json` for iOS lanes (e.g. release_firebase, Crashlytics). |
| `FIREBASE_APP_ID` | Secret | ios-release (firebase track), android-release (firebase) | Firebase app ID. For iOS dev distribution use this, or set `FIREBASE_APP_ID_IOS_DEV` for the iOS dev app. |
| `FIREBASE_APP_ID_IOS_DEV` | Secret | ios-release (firebase track) | Optional. iOS dev Firebase app ID for App Distribution. If unset, `release_firebase` falls back to `FIREBASE_APP_ID`. |

**Optional (only if you use a different cert repo):**

| Name | Type | Description |
|------|------|-------------|
| `MATCH_GIT_URL` | Secret or Variable | Git URL for the Match repo, e.g. `git@github.com:whilesmart/certificates.git`. Default in Matchfile is `git@github.com:whilesmart/certificates.git`. |

---

## Android

| Name | Type | Used by | Description |
|------|------|---------|-------------|
| `GOOGLE_SERVICES_ACCOUNT_BASE64` | Secret | deploy-with-fastlane, android-release | Google Play service account JSON, **base64-encoded**. Decoded to `google_service_account.json` in repo root. |
| `CREDENTIAL_FILE_CONTENT` | Secret | deploy-with-fastlane, android-release, ios-setup, ios-release | Firebase / Google service account JSON **raw string** for distribution. Written to `service_credentials_content.json`. |
| `ANDROID_KEYSTORE_FILE_BASE64` | Secret | deploy-with-fastlane | Release keystore (.jks) file content, **base64-encoded**. |
| `ANDROID_KEYSTORE_PASSWORD` | Secret | deploy-with-fastlane | Keystore and key password. |
| `APP_PACKAGE_NAME` | Variable | deploy-with-fastlane, android-release | Android applicationId, e.g. `com.whilesmart.trakli`. |
| `FIREBASE_APP_ID` | Secret | android-release (firebase track) | Firebase Android app ID (for App Distribution). |

---

## RevenueCat (public SDK keys)

Public SDK keys are safe to embed in the client binary, but **store keys (`appl_` / `goog_`) must not be committed**. CI injects them into `dart_defines/*.json` via `scripts/inject_revenuecat_dart_defines.sh` before Fastlane builds. Local development/staging dart_defines keep the Test Store `test_…` key only.

**Policy:** staging (`.stg`) is for release QA. Real store purchases are tested on the **production** package/bundle via **Production Store Testing** (`deploy-with-fastlane.yaml`): iOS → TestFlight, Android → Play Internal (`appl_` / `goog_` production keys). Staging Android App Distribution uses Test Store, not a separate Play catalog for `.stg`.

### How to ship a build for real IAP testing

1. Actions → **Production Store Testing (TestFlight + Play Internal)** → Run workflow.
2. Choose `both`, `ios`, or `android`.
3. Wait for:
   - **iOS:** build appears in App Store Connect → TestFlight (production app `com.whilesmart.trakli`).
   - **Android:** AAB lands on Play Console → Testing → Internal testing (`com.whilesmart.trakli`), status `completed` so licensed testers can install.
4. Install from TestFlight / Internal testing opt-in link and exercise purchases (sandbox Apple ID / Play license testers).

If Play rejects non-draft uploads on a still-draft listing, re-run Android with repo variable/secret override is not required in normal use; set env `PLAY_RELEASE_STATUS=draft` on the Android job only as a temporary workaround.

There are **5** RevenueCat public SDK keys in project `projd9d28b89` (one per RC app):

| RC app | Bundle / package | Key prefix |
|---|---|---|
| Test Store | (debug / staging App Distribution) | `test_…` |
| Trakli Android | `com.whilesmart.trakli` | `goog_…` |
| Trakli Android Staging | `com.whilesmart.trakli.stg` | `goog_…` (optional; unused while Play IAP is tested on prod) |
| Trakli iOS | `com.whilesmart.trakli` | `appl_…` |
| Trakli iOS Staging | `com.whilesmart.trakli.stg` | `appl_…` |

| Name | Type | Used by | Description |
|------|------|---------|-------------|
| `REVENUECAT_API_KEY_IOS_PRODUCTION` | Secret | deploy-with-fastlane | Production iOS public key (`appl_…`). |
| `REVENUECAT_API_KEY_ANDROID_PRODUCTION` | Secret | deploy-with-fastlane / Play Internal | Production Android public key (`goog_…`). |
| `REVENUECAT_API_KEY_IOS_STAGING` | Secret | staging-distribute (iOS TestFlight) | Staging iOS public key (`appl_…` for `.stg`). |
| `REVENUECAT_API_KEY_ANDROID_STAGING` | Secret | optional | Staging Android `goog_…`; not required if Play IAP is only tested on prod. |

### Flavor → key matrix

| Build / workflow | Flavor | Mode | Key |
|---|---|---|---|
| Local `mobile:development` | development | debug | Test Store `test_…` |
| Local / Firebase staging Android | staging | **debug** | Test Store `test_…` |
| Staging iOS → TestFlight | staging | release | `REVENUECAT_API_KEY_IOS_STAGING` |
| Production Store Testing → Play Internal | production | release | `REVENUECAT_API_KEY_ANDROID_PRODUCTION` |
| Production Store Testing → TestFlight | production | release | `REVENUECAT_API_KEY_IOS_PRODUCTION` |
| Tag release Android (`release.yaml`) | production | release | `REVENUECAT_API_KEY_ANDROID_PRODUCTION` |
| Tag release iOS (`release.yaml`) | production | release | `REVENUECAT_API_KEY_IOS_PRODUCTION` |

Release builds refuse a `test_…` key (Fastlane pre-check + runtime guard in `configureRevenueCat`).

---

## Summary checklist

**Secrets (Actions → Secrets):**

- `MATCH_DEPLOY_KEY`
- `MATCH_PASSWORD`
- `ASC_KEY_ID`
- `ASC_ISSUER_ID`
- `ASC_KEY_P8_BASE64`
- `GOOGLE_SERVICES_ACCOUNT_BASE64`
- `CREDENTIAL_FILE_CONTENT`
- `ANDROID_KEYSTORE_FILE_BASE64`
- `ANDROID_KEYSTORE_PASSWORD`
- `FIREBASE_APP_ID` (if using Android or iOS Firebase App Distribution)
- `FIREBASE_APP_ID_IOS_DEV` (optional; for iOS dev Firebase track; falls back to `FIREBASE_APP_ID`)
- `REVENUECAT_API_KEY_IOS_PRODUCTION`
- `REVENUECAT_API_KEY_ANDROID_PRODUCTION`
- `REVENUECAT_API_KEY_IOS_STAGING`
- `REVENUECAT_API_KEY_ANDROID_STAGING` (optional; not used for current staging Android path)

**Variables (Actions → Variables):**

- `APP_BUNDLE_ID` (e.g. `com.whilesmart.trakli`)
- `APP_PACKAGE_NAME` (e.g. `com.whilesmart.trakli`)

**Certificates repo:** Ensure the repo used by Match (default: `git@github.com:whilesmart/certificates.git`) exists and that the deploy key has access. Run **iOS Certificate Setup** (ios-setup.yml) once via workflow_dispatch to generate/update certs and profiles for `com.whilesmart.trakli`, `com.whilesmart.trakli.dev`, and `com.whilesmart.trakli.stg`. Staging uses bundle ID `com.whilesmart.trakli.stg`; no extra secrets beyond MATCH/ASC_*.
