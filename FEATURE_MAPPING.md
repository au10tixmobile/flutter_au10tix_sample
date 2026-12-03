# Feature Mapping Guide

Quick reference for removing features when generating custom projects from the Flutter implementation example.

All Dart source lives under `sample/lib/`. The primary hub is `main.dart` (`_HomePageState`). Custom UI pages are `sdc_page.dart`, `pfl_page.dart`, and `poa_page.dart`.

---

## Smart Document Capture (SDC)

**Files involved:** `main.dart`, `sdc_page.dart`, `pubspec.yaml`, `ios/Podfile`, `android/app/build.gradle.kts`, `ios/Runner/Info.plist`, `android/app/src/main/AndroidManifest.xml`

**To Remove Entire Feature:**

In `main.dart`:
1. Remove `import 'package:sdk_sdc_flutter/sdk_sdc_flutter.dart'` — **only if POA and Local Classification are also removed** (all three share this package)
2. Remove `import './sdc_page.dart'`
3. Remove `_sdcUIResult` state variable and `_useLocalSDC` state variable (if Local Classification is also removed)
4. Remove `_startSDCUI()` method
5. Remove `_sendFEC()` method (depends on `_sdcUIResult` and `SdkSdcFlutter.performFEC`)
6. Remove `_startSDC`-related route registration: `SDCPage.routeName: (ctx) => SDCPage()` from `MaterialApp.routes`
7. Remove SDC buttons from `_buildNavigationCard`: the `_btn('SDC – Front', ...)` and `_btn('SDC – Back', ...)` calls and their enclosing `_rowButtons` block
8. Remove SDC UI buttons from `_buildUIComponentsCard`: the `_btn('SDC UI – Front', ...)` and `_btn('SDC UI – Back', ...)` calls and their enclosing `_rowButtons` block
9. Remove `_buildLocalSDCCard()` call from `build()` and delete the `_buildLocalSDCCard` method (if Local Classification is also removed)
10. Remove `_sendFEC` button from `_buildActionsCard` (the `_btn('Send FEC', _sendFEC)` call)
11. Delete `sdc_page.dart`

In `pubspec.yaml`:
12. Remove `sdk_sdc_flutter` dependency — **only if POA and Local Classification are also removed**

In `ios/Podfile`:
13. Remove `pod 'Au10tixSmartDocumentCaptureUI'` — **only if POA and NFCScannerType.sdc NFC are also removed**

In `ios/Runner/Info.plist`:
14. Remove `NSCameraUsageDescription` — only if no other camera features remain (PFL, NFC, Video Session, ID Thickness)
15. Remove `NSPhotoLibraryUsageDescription` — only if POA is also removed

In `android/app/src/main/AndroidManifest.xml`:
16. Remove `android.permission.CAMERA` — only if no other camera features remain
17. Remove `READ_EXTERNAL_STORAGE` / `READ_MEDIA_IMAGES` — only if POA is also removed

---

## Passive Face Liveness (PFL)

**Files involved:** `main.dart`, `pfl_page.dart`, `pubspec.yaml`, `ios/Runner/Info.plist`, `android/app/src/main/AndroidManifest.xml`

**To Remove Entire Feature:**

In `main.dart`:
1. Remove `import 'package:sdk_pfl_flutter/sdk_pfl_flutter.dart'`
2. Remove `import './pfl_page.dart'`
3. Remove `_isF2F` and `_enableMicrophone` state variables
4. Remove `_startPFLUI()` method
5. Remove `_uploadFaceForCompare()` method (sets `_isF2F = true` and calls `Au10tix.updatePhotoForComparison`)
6. Remove PFL route registration: `PFLPage.routeName: (ctx) => PFLPage()` from `MaterialApp.routes`
7. Remove PFL navigation button from `_buildNavigationCard`: the `_btn('PFL', ...)` call
8. Remove PFL UI button from `_buildUIComponentsCard`: the `_btn('PFL UI', _startPFLUI)` call
9. Remove the `SwitchListTile` for `_enableMicrophone` from `_buildUIComponentsCard`
10. Remove `F2F Image Upload` button from `_buildActionsCard`
11. Delete `pfl_page.dart`

In `pubspec.yaml`:
12. Remove `sdk_pfl_flutter` dependency

In `ios/Runner/Info.plist`:
13. Remove `NSCameraUsageDescription` — only if no other camera features remain
14. Remove `NSMicrophoneUsageDescription` — only if Voice Consent and Video Session are also removed (and microphone is not needed elsewhere)

In `android/app/src/main/AndroidManifest.xml`:
15. Remove `android.permission.CAMERA` — only if no other camera features remain
16. Remove `android.permission.RECORD_AUDIO` — only if Voice Consent and Video Session are also removed

---

## Proof of Address (POA)

**Files involved:** `main.dart`, `poa_page.dart`, `pubspec.yaml`, `ios/Podfile`, `ios/Runner/Info.plist`, `android/app/src/main/AndroidManifest.xml`

**To Remove Entire Feature:**

In `main.dart`:
1. Remove `import './poa_page.dart'`
2. Remove `_startPOAUI()` method
3. Remove POA route registration: `POAPage.routeName: (ctx) => POAPage()` from `MaterialApp.routes`
4. Remove POA navigation button from `_buildNavigationCard`: the `_btn('POA', ...)` call
5. Remove POA UI button from `_buildUIComponentsCard`: the `_btn('POA UI', _startPOAUI)` call
6. Delete `poa_page.dart`

In `pubspec.yaml`:
7. Remove `sdk_sdc_flutter` dependency — **only if SDC and Local Classification are also removed**

In `ios/Podfile`:
8. Remove `pod 'Au10tixSmartDocumentCaptureUI'` — **only if SDC and NFCScannerType.sdc NFC are also removed**

In `ios/Runner/Info.plist`:
9. Remove `NSPhotoLibraryUsageDescription` — only if SDC is also removed

In `android/app/src/main/AndroidManifest.xml`:
10. Remove `READ_EXTERNAL_STORAGE` / `READ_MEDIA_IMAGES` — only if SDC is also removed

---

## NFC Passport

**Files involved:** `main.dart`, `pubspec.yaml`, `android/app/build.gradle.kts`, `ios/Runner/Info.plist`, `ios/Runner/Runner.entitlements`, `ios/Runner/Runner-Release.entitlements`, `ios/Runner.xcodeproj/project.pbxproj`, `android/app/src/main/AndroidManifest.xml`

**To Remove Entire Feature:**

In `main.dart`:
1. Remove `import 'package:sdk_nfc_flutter/sdk_nfc_flutter.dart'`
2. Remove `_nfcIsID` and `_nfcScannerType` state variables (type `NFCScannerType`)
3. Remove `_startNfcUI()` method
4. Remove `_buildNfcCard()` call from `build()` and delete the `_buildNfcCard` method
5. Remove the `NFCScannerType.sdc` radio option from `_buildNfcCard` — note: if only `NFCScannerType.sdc` is being removed (keeping `NFCScannerType.mrz`), remove only that `RadioListTile` and its `Expanded` wrapper

In `pubspec.yaml`:
6. Remove `sdk_nfc_flutter` dependency

In `ios/Podfile`:
7. Remove `pod 'Au10tixSmartDocumentCaptureUI'` — **only if SDC and POA are also removed** (this pod is the explicit Podfile entry required for NFCScannerType.sdc support; it is shared with SDC and POA)

In `android/app/build.gradle.kts`:
8. Remove `implementation(files("libs/NFC-release.aar"))`
9. Remove `implementation(files("libs/NFC-UI-release.aar"))`
10. Remove `implementation("org.jmrtd:jmrtd:0.8.5")`
11. Remove `implementation("com.madgag.spongycastle:prov:1.58.0.0")`
12. Remove `implementation("net.sf.scuba:scuba-sc-android:0.0.26")`
13. Delete the AAR files from `android/app/libs/`: `NFC-release.aar` and `NFC-UI-release.aar`

In `ios/Runner/Info.plist`:
14. Remove `NFCReaderUsageDescription`
15. Remove `com.apple.developer.nfc.readersession.iso7816.select-identifiers` array

In both `ios/Runner/Runner.entitlements` (Debug + Profile) and `ios/Runner/Runner-Release.entitlements` (Release):
16. Remove `com.apple.developer.nfc.readersession.formats` entry (and the `TAG` value)
17. Keep the file and its `com.apple.developer.devicecheck.appattest-environment` entry — App Attest is required by the SDK independent of NFC and is not tied to any single feature

In `ios/Runner.xcodeproj/project.pbxproj`:
18. Leave `CODE_SIGN_ENTITLEMENTS` wired for Debug/Profile (→ `Runner.entitlements`) and Release (→ `Runner-Release.entitlements`) — this wiring supports App Attest and is never removed by feature deletion

In `android/app/src/main/AndroidManifest.xml`:
19. Remove `android.permission.NFC`
20. Remove `android.hardware.nfc` `<uses-feature>` entry

---

## Voice Consent

**Note:** Voice Consent shares `sdk_vc_flutter` (pubspec) with Video Session and ID Thickness. Remove the package only if all three features are removed.

**Files involved:** `main.dart`, `pubspec.yaml`, `ios/Runner/Info.plist`, `android/app/src/main/AndroidManifest.xml`

**To Remove:**

In `main.dart`:
1. Remove `_vcShowConsent`, `_vcSessionTime`, `_vcConsentTextController` state variables
2. Remove `_vcConsentTextController.dispose()` call from the `dispose()` method
3. Remove `_startVoiceConsent()` method
4. Remove `_buildVoiceConsentCard()` call from `build()` and delete the `_buildVoiceConsentCard` method
5. Remove `import 'package:sdk_vc_flutter/sdk_vc_flutter.dart'` — **only if Video Session and ID Thickness are also removed**

In `pubspec.yaml`:
6. Remove `sdk_vc_flutter` dependency — **only if Video Session and ID Thickness are also removed**

In `ios/Runner/Info.plist`:
7. Remove `NSMicrophoneUsageDescription` — only if Video Session is also removed (and PFL microphone is also removed)

In `android/app/src/main/AndroidManifest.xml`:
8. Remove `android.permission.RECORD_AUDIO` — only if Video Session is also removed (and PFL microphone is also removed)

---

## Video Session

**Note:** Video Session shares `sdk_vc_flutter` (pubspec) with Voice Consent and ID Thickness. Remove the package only if all three features are removed.

**Files involved:** `main.dart`, `pubspec.yaml`, `ios/Runner/Info.plist`, `android/app/src/main/AndroidManifest.xml`

**To Remove:**

In `main.dart`:
1. Remove `_vsShowConsent`, `_vsSelfieDuration`, `_vsIdDuration`, `_vsConsentTextController` state variables
2. Remove `_vsConsentTextController.dispose()` call from the `dispose()` method
3. Remove `_startVideoSession()` method
4. Remove `_buildVideoSessionCard()` call from `build()` and delete the `_buildVideoSessionCard` method
5. Remove `import 'package:sdk_vc_flutter/sdk_vc_flutter.dart'` — **only if Voice Consent and ID Thickness are also removed**

In `pubspec.yaml`:
6. Remove `sdk_vc_flutter` dependency — **only if Voice Consent and ID Thickness are also removed**

In `ios/Runner/Info.plist`:
7. Remove `NSMicrophoneUsageDescription` — only if Voice Consent is also removed (and PFL microphone is also removed)

In `android/app/src/main/AndroidManifest.xml`:
8. Remove `android.permission.RECORD_AUDIO` — only if Voice Consent is also removed (and PFL microphone is also removed)

---

## ID Thickness

**Note:** ID Thickness shares `sdk_vc_flutter` (pubspec) with Voice Consent and Video Session. Remove the package only if all three features are removed.

**Files involved:** `main.dart`, `pubspec.yaml`, `ios/Runner/Info.plist`, `android/app/src/main/AndroidManifest.xml`

**To Remove:**

In `main.dart`:
1. Remove `_idtShowConsent`, `_idtFrontDuration`, `_idtBackDuration`, `_idtTiltedDuration`, `_idtInstructionsDuration`, `_idtConsentTextController` state variables
2. Remove `_idtConsentTextController.dispose()` call from the `dispose()` method
3. Remove `_startIDThickness()` method
4. Remove `_buildIDThicknessCard()` call from `build()` and delete the `_buildIDThicknessCard` method
5. Remove `import 'package:sdk_vc_flutter/sdk_vc_flutter.dart'` — **only if Voice Consent and Video Session are also removed**

In `pubspec.yaml`:
6. Remove `sdk_vc_flutter` dependency — **only if Voice Consent and Video Session are also removed**

In `ios/Runner/Info.plist`:
7. Remove `NSCameraUsageDescription` — only if no other camera features remain (SDC, PFL, NFC, Video Session)

---

## Local Classification (Local SDC)

Local Classification is surfaced in the UI as the `_buildLocalSDCCard` card (Download Models / Delete Models / Warmup / Use Locally toggle) and as the `localClassification` parameter passed to `SdkSdcFlutter.startSDCUI()`. It relies on the same `sdk_sdc_flutter` package as SDC and POA — no additional package is needed.

**To Remove:**

In `main.dart`:
1. Remove `_useLocalSDC`, `_isDownloadingModels`, `_isDeletingModels`, `_isWarmingUp` state variables
2. Remove `_downloadLocalSDCModels()` method (`SdkSdcFlutter.downloadModels()`)
3. Remove `_deleteLocalSDCModels()` method (`SdkSdcFlutter.deleteModels()`)
4. Remove `_warmupLocalSDC()` method (`SdkSdcFlutter.warmupClassificationManager()`)
5. Remove `_buildLocalSDCCard()` call from `build()` and delete the `_buildLocalSDCCard` method
6. In `_startSDCUI()`, remove the `localClassification: _useLocalSDC` named argument from the `SdkSdcFlutter.startSDCUI()` call (replace with `localClassification: false` or remove the parameter entirely if the SDK default is false)

**Note:** `sdk_sdc_flutter` is shared with SDC and POA. Do not remove it unless SDC, POA, and Local Classification are all removed.

---

## Suspicious Behavior Detection

Suspicious Behavior is a cross-cutting toggle that affects SDC (Au10tix UI path), PFL (both UI paths), and the Custom UI SDC/PFL pages.

**To Remove:**

In `main.dart`:
1. Remove `_enableSuspiciousBehavior` state variable
2. Remove `_suspiciousBehaviorConfig` computed getter (returns `SuspiciousBehaviorConfig()` or `null`)
3. Remove `SwitchListTile` for `Suspicious Behavior Detection` from `_buildUIComponentsCard`
4. In `_startSDCUI()`, remove the `suspiciousBehaviorConfig: _suspiciousBehaviorConfig` named argument from the `SdkSdcFlutter.startSDCUI()` call
5. In `_startPFLUI()`, remove the `suspiciousBehaviorConfig: _suspiciousBehaviorConfig` named argument from the `SdkPflFlutter.startPFLUI()` call
6. In `_buildNavigationCard`, remove `"enableSuspiciousBehavior": _enableSuspiciousBehavior` from the route arguments passed to both `SDCPage.routeName` and `PFLPage.routeName`

In `sdc_page.dart`:
7. Remove reading of `enableSuspiciousBehavior` from route arguments in `_startSDC()`
8. Remove `final config = enableSuspiciousBehavior ? SuspiciousBehaviorConfig() : null` expression
9. Replace `suspiciousBehaviorConfig: config` in `SdkSdcFlutter.startSDC()` call with `suspiciousBehaviorConfig: null` or remove the parameter

In `pfl_page.dart`:
10. Remove reading of `enableSuspiciousBehavior` from route arguments in `_startPFL()`
11. Remove `final config = enableSuspiciousBehavior ? SuspiciousBehaviorConfig() : null` expression
12. Replace `suspiciousBehaviorConfig: config` in `SdkPflFlutter.startPFL()` call with `suspiciousBehaviorConfig: null` or remove the parameter

**Note:** `SuspiciousBehaviorConfig` is provided by `sdk_sdc_flutter` for SDC and `sdk_pfl_flutter` for PFL. There is no separate package or pod to remove for this feature — it is part of the core SDC and PFL packages.

---

## UI Modes

The sample provides two UI paths for SDC, PFL, and POA: Au10tix UI (inline in `main.dart`) and Custom UI (dedicated pages). NFC, Voice Consent, Video Session, and ID Thickness have Au10tix UI only — Custom UI is not implemented for those features.

### SDC — Keep Au10tix UI, Remove Custom UI

Remove:
1. `import './sdc_page.dart'` from `main.dart`
2. `SDCPage.routeName: (ctx) => SDCPage()` route from `MaterialApp.routes`
3. `_btn('SDC – Front', ...)` and `_btn('SDC – Back', ...)` buttons and their `_rowButtons` block from `_buildNavigationCard`
4. Delete `sdc_page.dart`

### SDC — Keep Custom UI, Remove Au10tix UI

Remove:
1. `_startSDCUI()` method from `main.dart`
2. `_sdcUIResult` state variable from `main.dart`
3. `_btn('SDC UI – Front', ...)` and `_btn('SDC UI – Back', ...)` buttons and their `_rowButtons` block from `_buildUIComponentsCard`
4. `_btn('Send FEC', _sendFEC)` button and `_sendFEC()` method from `main.dart` — if FEC is not needed in the custom UI path

### PFL — Keep Au10tix UI, Remove Custom UI

Remove:
1. `import './pfl_page.dart'` from `main.dart`
2. `PFLPage.routeName: (ctx) => PFLPage()` route from `MaterialApp.routes`
3. `_btn('PFL', ...)` button from the `_rowButtons` block in `_buildNavigationCard`
4. Delete `pfl_page.dart`

### PFL — Keep Custom UI, Remove Au10tix UI

Remove:
1. `_startPFLUI()` method from `main.dart`
2. `_btn('PFL UI', _startPFLUI)` button from `_buildUIComponentsCard`

### POA — Keep Au10tix UI, Remove Custom UI

Remove:
1. `import './poa_page.dart'` from `main.dart`
2. `POAPage.routeName: (ctx) => POAPage()` route from `MaterialApp.routes`
3. `_btn('POA', ...)` button from the `_rowButtons` block in `_buildNavigationCard`
4. Delete `poa_page.dart`

### POA — Keep Custom UI, Remove Au10tix UI

Remove:
1. `_startPOAUI()` method from `main.dart`
2. `_btn('POA UI', _startPOAUI)` button from `_buildUIComponentsCard`

### NFC, Voice Consent, Video Session, ID Thickness

Custom UI is **not implemented** in this sample for these features. Only Au10tix UI is available. No UI layer removal rules apply.

---

## Deletion Rules — Shared Dependencies

### ALWAYS REQUIRED (never delete)

| Artifact | Reason |
|---|---|
| `sdk_core_flutter` in pubspec.yaml | Transitive dep required by all features; do not add or remove explicitly |
| `flutter` SDK dependency in pubspec.yaml | Required by the app |
| `permission_handler` in pubspec.yaml | Used for camera/microphone permission requests across multiple features |
| `ndkVersion = "27.0.12077973"` in build.gradle.kts | Required for all Android features |
| `minSdk = 26` in build.gradle.kts | Required for all Android features |

### Packages (pubspec.yaml) — Shared

| Package | Used By | Remove Only When |
|---|---|---|
| `sdk_sdc_flutter` | SDC, POA, Local Classification | All three are removed |
| `sdk_pfl_flutter` | PFL | PFL is removed |
| `sdk_nfc_flutter` | NFC | NFC is removed |
| `sdk_vc_flutter` | Voice Consent, Video Session, ID Thickness | All three are removed |
| `dio` | File upload helper (`uploadFile` in main.dart) | File upload functionality is removed |

### iOS Pods (ios/Podfile) — Shared

| Pod | Used By | Remove Only When |
|---|---|---|
| `Au10tixSmartDocumentCaptureUI` | SDC, POA, NFCScannerType.sdc (NFC) | SDC, POA, and NFC (or NFCScannerType.sdc) are all removed |

**Note:** `Au10tixPassiveFaceLivenessUI`, `Au10tixNFCPassportUI`, and `Au10tixVoiceConsentUI` are pulled in transitively through the Flutter packages (`sdk_pfl_flutter`, `sdk_nfc_flutter`, `sdk_vc_flutter`). They do not appear as explicit Podfile entries and are removed automatically when the corresponding Flutter package is removed. Only `Au10tixSmartDocumentCaptureUI` is declared explicitly in the Podfile (required for the NFCScannerType.sdc support path).

### iOS Permissions (ios/Runner/Info.plist) — Shared

| Permission Key | Used By | Remove Only When |
|---|---|---|
| `NSCameraUsageDescription` | SDC, PFL, NFC, Video Session, ID Thickness | All five are removed |
| `NSPhotoLibraryUsageDescription` | SDC (file upload), POA | Both SDC and POA are removed |
| `NSMicrophoneUsageDescription` | Voice Consent, Video Session, PFL (microphone enabled) | Voice Consent, Video Session, and PFL (microphone) are all removed |
| `NFCReaderUsageDescription` | NFC only | NFC is removed |
| `com.apple.developer.nfc.readersession.iso7816.select-identifiers` | NFC only | NFC is removed |

### Android Permissions (android/app/src/main/AndroidManifest.xml) — Shared

| Permission | Used By | Remove Only When |
|---|---|---|
| `android.permission.CAMERA` | SDC, PFL, NFC, Video Session, ID Thickness | All five are removed |
| `android.permission.RECORD_AUDIO` | Voice Consent, Video Session, PFL (microphone) | All three are removed |
| `android.permission.NFC` + `android.hardware.nfc` | NFC only | NFC is removed |

### Android NFC Native Libraries (android/app/build.gradle.kts) — NFC Only

| Artifact | Remove When |
|---|---|
| `libs/NFC-release.aar` | NFC is removed |
| `libs/NFC-UI-release.aar` | NFC is removed |
| `org.jmrtd:jmrtd` dependency | NFC is removed |
| `com.madgag.spongycastle:prov` dependency | NFC is removed |
| `net.sf.scuba:scuba-sc-android` dependency | NFC is removed |

### iOS NFC Entitlements — NFC Only

| Artifact | Remove When |
|---|---|
| `com.apple.developer.nfc.readersession.formats` in both `ios/Runner/Runner.entitlements` and `ios/Runner/Runner-Release.entitlements` | NFC is removed |

**Note:** Neither entitlements file is ever deleted, and `CODE_SIGN_ENTITLEMENTS` is never removed from `project.pbxproj` — both files also carry `com.apple.developer.devicecheck.appattest-environment` (`development` for Debug/Profile, `production` for Release), which the SDK requires regardless of which features are enabled.