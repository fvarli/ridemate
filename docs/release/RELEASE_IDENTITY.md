# RideMate — Release Identity

> **Status:** Locked · **Last updated:** 2026-12-16 · **Owner:** Velora (joint project)
> Permanent and near-permanent identity decisions for RideMate's release.
> RideMate is **not** a Lunexa app. Lunexa projects are personal; Velora is the brand for joint
> projects, with its own Google Play and (later) Apple developer accounts and signing keys.

## Locked decisions

| Field | Value | Notes |
|---|---|---|
| **applicationId / namespace** (Android) | `com.velora.ridemate` | **Permanent** after first Play upload |
| **Bundle identifier** (iOS) | `com.velora.ridemate` | Verified in `project.pbxproj`; tests use `.RunnerTests` |
| **Publisher / developer** | **Velora** | Separate Velora Play Developer account; Apple account later |
| **Website / contact** | `https://uselunexa.com` | Kept for now — see *Kept on purpose* |
| **Support email** | `hello@uselunexa.com` | Kept on purpose — see below |
| **Privacy URL** | `https://uselunexa.com/privacy/ridemate` | + `/tr/privacy/ridemate`; kept on purpose |
| **Initial market** | Türkiye — İstanbul pilot | Design board declares `İSTANBUL · PİLOT` |
| **Default locale** | `tr` (Turkish), with `en` as second locale | Design copy is 100% Turkish |
| **Currency** | `₺` TRY | Design board declares `TR · ₺ TRY` |
| **Versioning** | semver `versionName` + monotonic `versionCode` | Starts `0.1.0+1` (pre-release) |

## Rationale

**Namespace (`com.velora.ridemate`).** A flat `com.velora.<app>` root with no mutable
category segment. It replaced the bootstrap value `com.lunexa.ridemate` on 2026-12-16,
before any Play upload, signing key or Firebase project existed, so nothing outside this
repository referenced the old id. The Kotlin source lives under
`android/app/src/main/kotlin/com/velora/ridemate/`; `test/app/release_copy_test.dart`
asserts that the applicationId, namespace, Kotlin package and iOS bundle id agree and that
`com.lunexa` does not return to the native configuration.

**Kept on purpose.** The support email `hello@uselunexa.com`, the privacy URL
`https://uselunexa.com/privacy/ridemate` and the website `https://uselunexa.com` are
existing public surfaces, not app ownership, and stay until the owner decides otherwise.
Moving them to a Velora domain is a separate product/legal decision (the KVKK/privacy notice
must stay reachable at whatever URL the store listing names); it is not part of the package
migration. The backend's sender (`MAIL_FROM_ADDRESS`) is a deployment value, not code, and
follows the same rule.

Identifiers verified in both native configurations at bootstrap; no `com.example.*`
remains anywhere in the tree (a defect present in `lang_app`, avoided here).

**Platform minimums.** Android `minSdk 24` and iOS `13.0` are the values Flutter
3.41.1 generates by default (`FlutterExtension.minSdkVersion = 24`,
`IPHONEOS_DEPLOYMENT_TARGET = 13.0`). They match the intended baseline exactly, so
**no native override is applied** — the generated settings stand.

## Ecosystem separation

- Lunexa (personal): RPS Duel, Chess Rescue, Quietly and others, on `com.lunexa.*`, Lunexa
  accounts and keys.
- **Velora (joint): RideMate**, on `com.velora.*`, Velora accounts and keys. Never upload
  RideMate with a Lunexa Play account or sign it with a Lunexa app's key.

## Release signing

**There is no debug-key fallback, by construction.** `android/app/build.gradle.kts`
creates a release signing config only when `android/key.properties` exists. If a release
task is requested without it, the build stops at configuration time with a message naming
the file and the keys it needs. The Flutter template line that signed release builds with
the shared debug key is gone, and `test/app/android_release_config_test.dart` asserts it
cannot come back.

Debug builds need no private material and are unaffected.

### Creating the upload key (owner action — not done by tooling)

The upload key follows the owner's existing storage convention: one keystore per app in
`/home/fvarli/upload-keystores/`, outside every repository, with the alias `<app>_upload`.
The folder is shared with the Lunexa apps' keys, but RideMate's key is its own and belongs to
the Velora ecosystem.

| | |
|---|---|
| Keystore | `/home/fvarli/upload-keystores/ridemate_upload.jks` |
| Alias | `ridemate_upload` |
| Format | PKCS12 (keytool's default; one password covers the store and the key) |

Generate it only when the owner authorizes it. Do not pass `-storepass` or `-keypass`:
keytool then prompts for the password interactively, so it never lands in shell history or a
process listing.

```bash
test ! -e /home/fvarli/upload-keystores/ridemate_upload.jks   # never overwrite a key
keytool -genkeypair -v \
        -keystore /home/fvarli/upload-keystores/ridemate_upload.jks \
        -storetype PKCS12 -keyalg RSA -keysize 2048 -validity 10000 \
        -alias ridemate_upload
chmod 600 /home/fvarli/upload-keystores/ridemate_upload.jks
```

Then create `android/key.properties` in an editor, not with `echo`. It is **git-ignored at the
repository root and under `android/`; never committed, never pasted into CI in this phase**:

```properties
storeFile=/home/fvarli/upload-keystores/ridemate_upload.jks
storePassword=…
keyAlias=ridemate_upload
keyPassword=…        # PKCS12: the same value as storePassword
```

**Back the key up before the first build is handed out.** For sideloaded testers there is no key
reset: an APK signed with another key cannot update the installed app, so every tester would
have to uninstall it.

1. Record `sha256sum /home/fvarli/upload-keystores/ridemate_upload.jks`.
2. Copy the file to at least one place that is not this computer, such as an encrypted USB drive
   or the owner's password manager as an attachment.
3. Store the password in the password manager, separately from a USB copy.
4. Prove the copy: its `sha256sum` matches, and `keytool -list -keystore <copy>` opens it.

Never send the keystore or its password by chat or e-mail, and never commit either.

### Building and verifying the signed pilot APK

Run from the repository root with a clean tree on a CI-green commit. `heavy.sh` is the
workstation's build guard (one Gradle job at a time, memory check).

```bash
export PATH=/home/fvarli/dev/flutter/bin:$PATH
/home/fvarli/Desktop/MobileProjects/lunexa-tools/ops/heavy.sh gradle -- \
  flutter build apk --release \
  --dart-define=RIDEMATE_API_BASE_URL=https://api.ridemate.ferzendervarli.com

APK=build/app/outputs/flutter-apk/app-release.apk
TOOLS=/home/fvarli/Android/Sdk/build-tools/36.1.0
"$TOOLS"/apksigner verify --verbose --print-certs "$APK"
"$TOOLS"/aapt2 dump badging "$APK" | grep -E "package:|debuggable"
keytool -list -v -keystore /home/fvarli/upload-keystores/ridemate_upload.jks -alias ridemate_upload | grep SHA256
git rev-parse HEAD && sha256sum "$APK"
```

Record the last two lines together in the handoff. Testers receive the file whose SHA-256 was
recorded, never a rebuilt one. Each new pilot build needs a higher `versionCode` in
`pubspec.yaml`, or Android refuses the update.

The checks:

* `apksigner` reports `Verifies`, and its certificate SHA-256 equals the keystore's
  (`keytool` prints it in capitals with colons, `apksigner` in lower case without).
* The package is `com.velora.ridemate` and no `application-debuggable` line appears.
* The base URL is HTTPS. Release builds have no cleartext exception, so a plain-HTTP URL would
  fail at the first request.

### Deliberately unsigned artifacts

For structural verification only:

```bash
flutter build apk --release -Pridemate.allowUnsignedRelease=true
```

This is an explicitly named path so that "the release build succeeded" can never quietly
mean "unsigned". The artifact cannot be installed as an update or uploaded to Play —
verified with `apksigner verify`, which reports `DOES NOT VERIFY`.

## Open items before first publish

- [ ] Store title (must fit 30 chars on Play, 30 on App Store)
- [ ] Store category — likely *Travel & Local* (Play) / *Travel* (App Store)
- [ ] App icon (`flutter_launcher_icons` added at that point, not before)
- [ ] Data-safety / privacy-nutrition declarations. Base them on what the shipped build
      does (`PRIVACY_NOTICE_DRAFT.md`), not on planned features
- [ ] **Signing keystore.** The *mechanism* is prepared and fail-closed (see above), and
      the ignore rules are in place before any key exists. The item stays **open** until a
      real private upload keystore exists and a signed release artifact has been built and
      verified. Phase 7 could not and did not test real signing.
