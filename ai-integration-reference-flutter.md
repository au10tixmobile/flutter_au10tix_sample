# Au10tix SDK — AI Integration Reference (Flutter)

This file is an **interactive integration guide** for the Au10tix Flutter SDK. It defines a step-by-step setup wizard that an AI coding assistant uses to help a developer integrate the SDK into their Flutter project.

**How this works:** When a developer opens this file and asks you to run it, please walk them through the wizard defined in the sections below — one step at a time — then write the generated files directly into their project. The wizard collects a few selections, then you generate all the necessary Dart files, `pubspec.yaml` changes, iOS Podfile, and Android build settings automatically.

---

## Wizard Protocol

Please follow these guidelines throughout the wizard:

- This guide is for Flutter (Dart) — generating both iOS and Android integration layers automatically.
- Use your interactive question tool (AskUserQuestion) to present each step as selectable options — radio buttons for single-choice questions, checkboxes for multi-select questions. No typing required.
- Ask one step at a time. Collect all answers before writing any code.
- Once the developer confirms their selections in Step 4, write all integration files directly to disk using your file tools — do not just paste code into the chat.

**When writing files:**
- Look for the `pubspec.yaml` in the open workspace to detect the project root and project name automatically.
- Create one file per logical unit: `home_screen.dart`, `sdc_page.dart`, `pfl_page.dart`, etc.
- Update `pubspec.yaml` (add only the needed packages), patch `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`, and `ios/Podfile`.
- After all files are written, print a summary list of every file created or modified with its full path.

---

### Step 1 — UI Layer

Present exactly this:

```
👋 Welcome to the Au10tix Flutter SDK Integration Wizard!
Just select an option at each step — no typing needed.

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Do you want Au10tix to manage the UI?
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  1️⃣  Au10tix UI ⭐ (recommended)
      Use the prebuilt full-screen SDK screens.
      Fastest to integrate. All features available.

  2️⃣  Custom UI
      Drive the SDK camera session yourself using
      Au10tixCameraView and manual capture controls.
      Available for SDC, PFL, and POA only.
```

---

### Step 2 — Features

**If Step 1 = Au10tix UI**, ask three sequential AskUserQuestion calls (multi-select):

**Sub-question 2a** — Main features:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  What features do you want to include?
  (Select one or more)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  1️⃣  Smart Document Capture (SDC)
      Capture document images with guided quality checks.
  2️⃣  Passive Face Liveness (PFL)
      Verify selfie liveness without active user challenge.
  3️⃣  Proof of Address (POA)
      Capture and validate proof-of-address documents.
  4️⃣  NFC Passport
      Read passport chip data using NFC.
```

**Sub-question 2b** — SDC add-ons:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Any SDC add-ons?
  (Select one or more)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  1️⃣  Back Side
      Capture the back of the document in addition to the front.
  2️⃣  Local Classification
      Run document classification on-device.
  3️⃣  Suspicious Behavior Detection
      Detect spoofing during capture. Applies to SDC and PFL.
```

**Sub-question 2c** — Additional features:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Any additional features?
  (Select one or more)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  1️⃣  Voice Consent
      Capture user voice consent within the verification flow.
  2️⃣  Video Session
      Capture guided verification video as part of the flow.
  3️⃣  ID Thickness
      Capture angles for ID thickness and anti-spoof checks.
```

---

**If Step 1 = Custom UI**, ask two sequential AskUserQuestion calls (multi-select):

**Sub-question 2a** — Main features:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  What features do you want to include?
  (Select one or more)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  1️⃣  Smart Document Capture (SDC)
  2️⃣  Passive Face Liveness (PFL)
  3️⃣  Proof of Address (POA)

  ⚠️  NFC, Voice Consent, Video Session, and ID Thickness
      are not available in Custom UI mode.
```

**Sub-question 2b** — SDC add-ons:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Any SDC add-ons?
  (Select one or more)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  1️⃣  Back Side
  2️⃣  Local Classification
  3️⃣  Suspicious Behavior Detection
      Applies to both SDC and PFL when both are selected.
```

---

### Step 3 — Capabilities

Present exactly this:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  Which backend capabilities should be included?
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  1️⃣  Yes — Upload to Au10tix Backend for Processing
            After all captures are complete, send data to
            AU10TIX for analysis and receive a final
            verification result (approved / rejected).

  2️⃣  No  — Captures only, no backend processing.
```

---

### Step 4 — Confirm & Generate

**Before showing the summary card**, check whether a Flutter project exists in the open workspace at all — not just whether `pubspec.yaml` has a `name:` field.

- **No Flutter project found** (no `pubspec.yaml` anywhere in the workspace — e.g. an empty folder or a folder containing only this reference file): ask the developer whether you should scaffold one now, since none of the file-patching steps below have anything to patch yet. If they agree: locate a Flutter SDK (check `flutter --version` on `PATH` first, then common install locations such as `~/development/flutter`, `~/flutter`, or `~/Documents/**/flutter/bin`), add it to `PATH` for the session if needed, and run `flutter create --project-name <name> --org <org> .` in the workspace root. Derive `<name>` from the folder name (snake_case) unless the developer specifies one; ask for `<org>` if it isn't obvious. Only after this succeeds should you continue to the checks below.
- **Project found, name detected from `pubspec.yaml`**: proceed straight to the summary card below.
- **Project found, name missing/unreadable**: ask as a plain question:

  > What is your Flutter **project name**? (the `name:` value in your `pubspec.yaml`, e.g. `my_app`)

**Summary card** (show only after project name is known):

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ✅ Your selections:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  UI Layer      → [answer]
  Features      → [answer]
  Capabilities  → [answer]
  Project name  → [name]

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

Then present an AskUserQuestion (single-select) with these options:
- **Yes, generate all files** ⭐
- **Cancel**

Once the user confirms, **create the following files in the project** in this order:

1. **`pubspec.yaml`** — add missing packages only (see Dependencies — pubspec.yaml section)
2. **`android/app/build.gradle.kts`** — patch minSdk and NFC deps if selected (see Android Build Settings section)
3. **`android/app/src/main/AndroidManifest.xml`** — add missing permission entries (see Android Permissions section)
4. **`ios/Podfile`** — add both CocoaPods sources, `Au10tixSmartDocumentCaptureUI` pod if NFC selected, and `post_install` block (see iOS Podfile section)
5. **`ios/Runner/Info.plist`** — add missing privacy permission keys (see iOS Permissions section)
   5a. **`ios/Runner/Runner.entitlements`** — **If NFC was selected**, create this file with the NFC entitlement (see iOS NFC Entitlements section). Then edit `ios/Runner.xcodeproj/project.pbxproj` to add `CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;` to the Debug, Release, **and Profile** `buildSettings` of the Runner target — all three exist in a standard `flutter create` project.
6. **`lib/screens/home_screen.dart`** — SDK initialisation screen

**If UI Layer = Au10tix UI:**

7. **`lib/main.dart`** — app entry with all feature buttons inline (no separate pages)
8. After writing all files, print a **summary list** of every file created/modified with its full path, then list the Flutter Common Pitfalls.

**If UI Layer = Custom UI:**

7. **`lib/main.dart`** — app entry with routes to feature pages
8. **`lib/sdc_page.dart`** — if SDC selected
9. **`lib/pfl_page.dart`** — if PFL selected
10. **`lib/poa_page.dart`** — if POA selected
11. After writing all files, print a **summary list** of every file created/modified with its full path, then list the Flutter Common Pitfalls.

---

## FLUTTER REFERENCE DATA

Use the sections below to compose the generated code.

---

### Dependencies — pubspec.yaml

> **AI ASSISTANT — CRITICAL RULE:** Add only the packages for selected features. Never add `sdk_core_flutter` explicitly — it is a transitive dependency of every feature package. Add `dio` only if SDC or POA is selected (file upload support).

```yaml
dependencies:
  flutter:
    sdk: flutter

  # Add only the feature packages you need.
  # sdk_core_flutter is a transitive dependency — do NOT add it explicitly.
  sdk_sdc_flutter: 4.8.0    # SDC + POA
  sdk_pfl_flutter: 4.8.0    # PFL
  sdk_nfc_flutter: 4.8.0    # NFC Passport
  sdk_vc_flutter: 4.8.0     # Voice Consent + Video Session + ID Thickness

  permission_handler: ^11.1.0
  dio: ^5.8.0+1              # Only needed if SDC or POA is selected (canUpload: true)
```

---

### Android Build Settings

> **AI ASSISTANT — MANDATORY STEP.** Edit `android/app/build.gradle.kts` directly to apply the settings below. `minSdk` is required for all integrations. Do not pin `ndkVersion` — let Flutter/AGP resolve the default. NFC dependencies are added to the `dependencies {}` block only if NFC was selected.

**Settings to apply on the app target:**

| Setting | Value |
|---------|-------|
| `minSdk` | `26` |
| `jvmTarget` | `"11"` |

**NFC-only Android dependencies** (add only if NFC selected):

```kotlin
dependencies {
    implementation(files("libs/NFC-release.aar"))
    implementation(files("libs/NFC-UI-release.aar"))
    implementation("org.jmrtd:jmrtd:0.8.5")
    implementation("com.madgag.spongycastle:prov:1.58.0.0")
    implementation("net.sf.scuba:scuba-sc-android:0.0.26")
    implementation("com.google.android.gms:play-services-mlkit-text-recognition:19.0.1")
}
```

> **NFC AAR files:** `NFC-release.aar` and `NFC-UI-release.aar` must be copied into `android/app/libs/`. These files are provided by your Au10tix integration engineer.

Full `build.gradle.kts` shape (minimum required changes):

```kotlin
android {
    compileSdk = flutter.compileSdkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    defaultConfig {
        minSdk = 26                   // required
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    kotlinOptions {
        jvmTarget = "11"
    }
}
```

---

### Android Permissions

> **AI ASSISTANT:** Edit `android/app/src/main/AndroidManifest.xml`. Add only the permissions for selected features. Camera is always required.

```xml
<!-- Camera — always required -->
<uses-permission android:name="android.permission.CAMERA" />

<!-- Microphone — required for Voice Consent / Video Session / ID Thickness -->
<uses-permission android:name="android.permission.RECORD_AUDIO" />

<!-- NFC — required for NFC Passport only -->
<uses-permission android:name="android.permission.NFC" />
<uses-feature android:name="android.hardware.nfc" android:required="false" />
```

> **Runtime permissions:** Always call `await [Permission.camera, Permission.microphone].request()` before launching any feature. `permission_handler` handles this cross-platform.

---

### iOS Podfile

> **AI ASSISTANT — MANDATORY.** Check whether `ios/Podfile` already exists.
>
> - **If it exists:** preserve everything already in it (in particular the `flutter_root` function and the `require File.expand_path(...podhelper...)` line — those are what *define* `flutter_ios_podfile_setup`/`flutter_install_all_ios_pods`/`flutter_additional_ios_build_settings`; without them the Podfile is invalid and `pod install` fails immediately with `undefined local variable or method 'flutter_ios_podfile_setup'`). Only add the two CocoaPods `source` lines, the `Au10tixSmartDocumentCaptureUI` pod (if NFC selected), and the extra `post_install` build settings.
> - **If it does not exist yet** (common right after `flutter create`, since Flutter only generates `ios/Podfile` lazily): write the full template below, which includes Flutter's own required boilerplate plus the Au10tix additions. Do NOT drop the `flutter_root`/`require` block — it is not optional decoration, it is the only thing that makes `flutter_ios_podfile_setup` resolve.
>
> Add `pod 'Au10tixSmartDocumentCaptureUI', '4.8.0'` **only if NFC was selected** (required for `NFCScannerType.sdc` support). Keep the `post_install` block's Flutter call (`flutter_additional_ios_build_settings`) and only append the extra `build_settings` lines shown — do NOT remove or reorder what's already there.
>
> **Expected noise, not a failure:** `pod install` prints warnings like `The iOS deployment target 'IPHONEOS_DEPLOYMENT_TARGET' is set to 11.0, but the range of supported deployment target versions is 12.0 to ...` for several `Au10tix*` pods. These are cosmetic — the pods still build and run fine against `platform :ios, '14.0'` above. Don't treat them as something to fix.

```ruby
source 'https://github.com/CocoaPods/Specs.git'
source 'https://github.com/au10tixmobile/iOS_Artifacts_cocoapods_spec.git'

platform :ios, '14.0'

# CocoaPods analytics sends network stats synchronously affecting flutter build latency.
ENV['COCOAPODS_DISABLE_STATS'] = 'true'

project 'Runner', {
  'Debug' => :debug,
  'Profile' => :release,
  'Release' => :release,
}

def flutter_root
  generated_xcode_build_settings_path = File.expand_path(File.join('..', 'Flutter', 'Generated.xcconfig'), __FILE__)
  unless File.exist?(generated_xcode_build_settings_path)
    raise "#{generated_xcode_build_settings_path} must exist. If you're running pod install manually, make sure flutter pub get is executed first"
  end

  File.foreach(generated_xcode_build_settings_path) do |line|
    matches = line.match(/FLUTTER_ROOT\=(.*)/)
    return matches[1].strip if matches
  end
  raise "FLUTTER_ROOT not found in #{generated_xcode_build_settings_path}. Try deleting Generated.xcconfig, then run flutter pub get"
end

# This line is what actually defines flutter_ios_podfile_setup / flutter_install_all_ios_pods /
# flutter_additional_ios_build_settings below — do not omit it.
require File.expand_path(File.join('packages', 'flutter_tools', 'bin', 'podhelper'), flutter_root)

flutter_ios_podfile_setup

target 'Runner' do
  use_frameworks!
  use_modular_headers!

  flutter_install_all_ios_pods File.dirname(File.realpath(__FILE__))
  target 'RunnerTests' do
    inherit! :search_paths
  end

  # Required for NFC SDC scanner type support — add only if NFC was selected
  pod 'Au10tixSmartDocumentCaptureUI', '4.8.0'
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['BUILD_LIBRARY_FOR_DISTRIBUTION'] = 'YES'
      config.build_settings['CODE_SIGNING_ALLOWED'] = 'NO'
      config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= [
        '$(inherited)',
        'PERMISSION_CAMERA=1',
      ]
    end
  end
end
```

---

### iOS Permissions (Info.plist)

> **AI ASSISTANT:** Edit `ios/Runner/Info.plist`. Add only the keys for selected features.

```xml
<!-- Camera — always required -->
<key>NSCameraUsageDescription</key>
<string>Camera access is required to capture documents and selfie photos for identity verification.</string>

<!-- Photo Library — required if canUpload: true (SDC / POA) -->
<key>NSPhotoLibraryUsageDescription</key>
<string>Photo library access is needed to upload images for verification.</string>

<!-- Microphone — required for Voice Consent / Video Session / ID Thickness -->
<key>NSMicrophoneUsageDescription</key>
<string>Microphone access is needed for voice consent recording.</string>

<!-- NFC — required for NFC Passport only -->
<key>NFCReaderUsageDescription</key>
<string>NFC access is needed to read your passport chip.</string>
<key>com.apple.developer.nfc.readersession.iso7816.select-identifiers</key>
<array>
  <string>A0000002471001</string>
  <string>A0000002472001</string>
</array>
```

> **AI ASSISTANT — MANDATORY when NFC is selected.** The Info.plist keys alone are NOT sufficient. NFC also requires the **Near Field Communication Tag Reading** entitlement. You must:
> 1. Create `ios/Runner/Runner.entitlements` with the content below (or update the existing file to add the NFC key).
> 2. Edit `ios/Runner.xcodeproj/project.pbxproj` to add `CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements;` to the Debug, Release, **and Profile** `buildSettings` of the Runner target — a plain `flutter create` project has all three, and Profile is easy to miss since only two are usually mentioned. Missing it doesn't surface until someone tries a Profile/headless device build (see the Common Pitfalls entry on headless `flutter run`), where it fails to sign because the Profile config's identity/team is out of sync with the other two.
> 3. **Automatic signing (default):** steps 1 and 2 are usually sufficient — Xcode detects the new entitlement and updates the provisioning profile automatically on the next build. If a plain `flutter build ios` still fails with `doesn't include the NFC Tag Reading capability` after steps 1–2 are in place, force the refresh directly with `xcodebuild -workspace ios/Runner.xcworkspace -scheme Runner -destination "generic/platform=iOS" -allowProvisioningUpdates build` — `flutter build`/`flutter run` don't always pass through the provisioning-update request that `xcodebuild` needs to fetch a profile with the new capability.
> 4. **Manual signing only:** the developer must also enable the NFC capability in the Apple Developer Portal → Certificates, Identifiers & Profiles → select the App ID → enable Near Field Communication Tag Reading, then regenerate and reinstall the provisioning profile.
>
> **AI ASSISTANT — check the signing team BEFORE building.** NFC's entitlement cannot be provisioned on a **personal (free) Apple ID team** — only a paid Apple Developer Program membership supports it. Building anyway fails late, during codesign, with `Cannot create an iOS App Development provisioning profile ... Personal development teams ... do not support the NFC Tag Reading capability`, which reads like a project misconfiguration but isn't one. Before running a device build with NFC selected:
> - Run `security find-identity -v -p codesigning` to list available signing identities. A "Distribution"/organization identity (e.g. `Apple Distribution: <Company> (<TEAMID>)`) usually indicates a paid team; a lone `Apple Development: <Personal Name>` identity may be a free personal team.
> - If more than one team/identity is available, or you're unsure which is paid, ask the developer which `DEVELOPMENT_TEAM` (Team ID) to use rather than guessing — then set it consistently in the Debug, Release, **and Profile** `buildSettings` of the Runner target in `project.pbxproj`. A mismatched team on any one of the three causes `cannot be registered to your development team because it is not available` the moment that config is built, since the bundle ID is by then already claimed under one of the other teams.
> - If only a personal team is available, tell the developer NFC cannot be built to a device until they have (or are added to) a paid Apple Developer Program team — don't spend build cycles debugging the resulting signing error as if it were a code problem.

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>com.apple.developer.nfc.readersession.formats</key>
  <array>
    <string>TAG</string>
  </array>
</dict>
</plist>
```

---

### SDK Initialisation

```dart
// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sdk_core_flutter/sdk_core_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isAuth = false;
  bool _isStarting = false;
  final TextEditingController _workflowController = TextEditingController();

  @override
  void dispose() {
    _workflowController.dispose();
    super.dispose();
  }

  Future<void> _handleStart() async {
    final trimmed = _workflowController.text.trim();
    if (trimmed.isEmpty) return;
    setState(() => _isStarting = true);
    try {
      await Au10tix.init(trimmed);
      if (mounted) Navigator.of(context).pushReplacementNamed('/hub');
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message ?? 'Initialization failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isStarting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isAuth) ...[
                const Text('Paste your workflow response'),
                const SizedBox(height: 16),
                Expanded(
                  child: TextField(
                    controller: _workflowController,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    decoration: const InputDecoration(
                      hintText: 'Paste workflow response here...',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ] else
                const Spacer(),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isStarting
                    ? null
                    : (_isAuth ? _handleStart : () => setState(() => _isAuth = true)),
                child: _isStarting
                    ? const CircularProgressIndicator()
                    : Text(_isAuth ? 'Initialize SDK' : 'Start'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

---

### Flutter Feature: Smart Document Capture (SDC)

**SDC Add-on: Back Side** — Call `startSDCUI(isFrontSide: false)` (or `startSDC(isFrontSide: false)` in Custom UI) after the front capture completes.

**SDC Add-on: Local Classification** — Set `localClassification: true`. To pre-download models at app startup (recommended): `await SdkSdcFlutter.downloadModels()`. The SDK falls back to server classification automatically if models are not yet on device.

**SDC Add-on: Suspicious Behavior** — Pass `suspiciousBehaviorConfig: SuspiciousBehaviorConfig()`. Result is available in the returned map.

#### Au10tix UI

```dart
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sdk_sdc_flutter/sdk_sdc_flutter.dart';

Future<void> startSDCUI({
  bool isFrontSide = true,
  bool localClassification = false,
  SuspiciousBehaviorConfig? suspiciousBehaviorConfig,
}) async {
  await Permission.camera.request();
  if (!await Permission.camera.isGranted) return;
  try {
    final result = await SdkSdcFlutter.startSDCUI(
      uiConfig: UIConfig(
        showIntroScreen: true,
        showCloseButton: true,
        showPrimaryButton: true,
        canUpload: true,
      ),
      isFrontSide: isFrontSide,
      localClassification: localClassification,
      suspiciousBehaviorConfig: suspiciousBehaviorConfig,
    );
    print('SDC result: $result');
  } on PlatformException catch (e) {
    print('SDC error: ${e.message}');
  }
}
```

#### Custom UI

```dart
// lib/sdc_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sdk_core_flutter/sdk_core_flutter.dart';
import 'package:sdk_sdc_flutter/sdk_sdc_flutter.dart';

class SDCPage extends StatefulWidget {
  static const routeName = '/sdc';
  @override
  State<SDCPage> createState() => _SDCPageState();
}

class _SDCPageState extends State<SDCPage> {
  String _statusText = 'Initialising…';
  bool _isFrontSide = true;

  @override
  void initState() {
    super.initState();
    _startSession();
  }

  @override
  void dispose() {
    SdkSdcFlutter.stopSession();
    super.dispose();
  }

  Future<void> _startSession() async {
    await Permission.camera.request();
    try {
      await SdkSdcFlutter.startSDC(
        isFrontSide: _isFrontSide,
        suspiciousBehaviorConfig: SuspiciousBehaviorConfig(),
      );
      SdkSdcFlutter.streamSdkUpdates().listen((event) {
        if (!mounted) return;
        setState(() => _statusText = SdkSdcFlutter.getSDCTextUpdates(event));
      });
    } on PlatformException catch (e) {
      setState(() => _statusText = e.message ?? 'Error');
    }
  }

  Future<void> _capture() async {
    try {
      final result = await SdkSdcFlutter.onCaptureClicked();
      print('SDC captured: $result');
    } on PlatformException catch (e) {
      print('SDC capture error: ${e.message}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isFrontSide ? 'ID Front' : 'ID Back')),
      body: Stack(
        children: [
          Au10tixCameraView(featureHandlerFn: (_) {}),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_statusText,
                       style: const TextStyle(color: Colors.white, fontSize: 16)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _capture, child: const Text('Capture')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

---

### Flutter Feature: Proof of Address (POA)

> POA is part of `sdk_sdc_flutter` — no separate package required.

#### Au10tix UI

```dart
import 'package:flutter/services.dart';
import 'package:sdk_sdc_flutter/sdk_sdc_flutter.dart';

Future<void> startPOAUI() async {
  try {
    final result = await SdkSdcFlutter.startPOAUI(
      uiConfig: UIConfig(
        showIntroScreen: true,
        showCloseButton: true,
        showPrimaryButton: true,
        canUpload: true,
      ),
    );
    print('POA result: $result');
  } on PlatformException catch (e) {
    print('POA error: ${e.message}');
  }
}
```

#### Custom UI

```dart
// lib/poa_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sdk_core_flutter/sdk_core_flutter.dart';
import 'package:sdk_sdc_flutter/sdk_sdc_flutter.dart';

class POAPage extends StatefulWidget {
  static const routeName = '/poa';
  @override
  State<POAPage> createState() => _POAPageState();
}

class _POAPageState extends State<POAPage> {
  String _statusText = 'Position document in frame';

  @override
  void initState() {
    super.initState();
    _startSession();
  }

  @override
  void dispose() {
    SdkSdcFlutter.stopSession();
    super.dispose();
  }

  Future<void> _startSession() async {
    try {
      await SdkSdcFlutter.startPOA();
      SdkSdcFlutter.streamSdkUpdates().listen((event) {
        if (!mounted) return;
        setState(() => _statusText = SdkSdcFlutter.getPOATextUpdates(event));
      });
    } on PlatformException catch (e) {
      setState(() => _statusText = e.message ?? 'Error');
    }
  }

  Future<void> _capture() async {
    final result = await SdkSdcFlutter.onCaptureClicked(isPOA: true);
    print('POA captured: $result');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Proof of Address')),
      body: Stack(
        children: [
          Au10tixCameraView(featureHandlerFn: (_) {}),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_statusText,
                       style: const TextStyle(color: Colors.white, fontSize: 16)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _capture, child: const Text('Capture')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

---

### Flutter Feature: Passive Face Liveness (PFL)

**PFL Add-on: Suspicious Behavior** — Pass `suspiciousBehaviorConfig: SuspiciousBehaviorConfig()`. Result is available in the returned map.

#### Au10tix UI

```dart
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sdk_pfl_flutter/sdk_pfl_flutter.dart';

Future<void> startPFLUI({
  bool enableMicrophone = true,
  SuspiciousBehaviorConfig? suspiciousBehaviorConfig,
}) async {
  await [Permission.camera, Permission.microphone].request();
  if (!await Permission.camera.isGranted) return;
  try {
    final result = await SdkPflFlutter.startPFLUI(
      uiConfig: UIConfig(
        showIntroScreen: true,
        showCloseButton: true,
        showPrimaryButton: true,
      ),
      enableMicrophone: enableMicrophone,
      suspiciousBehaviorConfig: suspiciousBehaviorConfig,
    );
    print('PFL result: $result');
  } on PlatformException catch (e) {
    print('PFL error: ${e.message}');
  }
}
```

#### Custom UI

```dart
// lib/pfl_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sdk_core_flutter/sdk_core_flutter.dart';
import 'package:sdk_pfl_flutter/sdk_pfl_flutter.dart';

class PFLPage extends StatefulWidget {
  static const routeName = '/pfl';
  @override
  State<PFLPage> createState() => _PFLPageState();
}

class _PFLPageState extends State<PFLPage> {
  String _statusText = 'Look at the camera';

  @override
  void initState() {
    super.initState();
    _startSession();
  }

  @override
  void dispose() {
    SdkPflFlutter.stopSession();
    super.dispose();
  }

  Future<void> _startSession() async {
    await [Permission.camera, Permission.microphone].request();
    try {
      await SdkPflFlutter.startPFL(
        enableMicrophone: true,
        suspiciousBehaviorConfig: SuspiciousBehaviorConfig(),
      );
      SdkPflFlutter.streamPFLUpdates().listen((event) {
        if (!mounted) return;
        setState(() => _statusText = SdkPflFlutter.getPFLTextUpdates(event));
      });
    } on PlatformException catch (e) {
      setState(() => _statusText = e.message ?? 'Error');
    }
  }

  Future<void> _capture() async {
    final result = await SdkPflFlutter.onCaptureClicked();
    print('PFL capture: $result');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Face Liveness')),
      body: Stack(
        children: [
          Au10tixCameraView(
            featureHandlerFn: (_) {},
            viewType: 'au10tixCameraViewPFL',
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_statusText,
                       style: const TextStyle(color: Colors.white, fontSize: 16)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: _capture, child: const Text('Capture')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

---

### Flutter Feature: NFC Passport (Au10tix UI only)

```dart
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sdk_nfc_flutter/sdk_nfc_flutter.dart';

Future<void> startNFCUI({bool isID = false}) async {
  await Permission.camera.request();
  if (!await Permission.camera.isGranted) return;

  final isAvailable = await SdkNfcFlutter.isNfcAvailable();
  if (!isAvailable) {
    print('NFC not available on this device');
    return;
  }

  try {
    final result = await SdkNfcFlutter.startUI(
      uiConfig: UIConfig(
        showIntroScreen: true,
        showCloseButton: true,
        showPrimaryButton: true,
      ),
      isID: isID,
      scannerType: NFCScannerType.mrz, // or NFCScannerType.sdc
    );
    print('NFC result: $result');
  } on PlatformException catch (e) {
    print('NFC error: ${e.message}');
  }
}
```

> **Scanner types:** `NFCScannerType.mrz` — camera scans the MRZ zone before NFC read. `NFCScannerType.sdc` — uses SDC camera for MRZ scanning; requires `pod 'Au10tixSmartDocumentCaptureUI', '4.8.0'` in the Podfile (added automatically by the wizard).
>
> **Android NFC:** `NFC-release.aar` and `NFC-UI-release.aar` must be present in `android/app/libs/`. Copy them from your Au10tix engineer. The wizard adds all required Gradle dependencies automatically.

---

### Flutter Feature: Voice Consent (Au10tix UI only)

```dart
import 'package:flutter/services.dart';
import 'package:sdk_vc_flutter/sdk_vc_flutter.dart';

Future<void> startVoiceConsentUI() async {
  try {
    final result = await SdkVcFlutter.startVCUI(
      vcSessionTime: 20.0,  // 5–30 seconds
      consentText: 'I agree to provide my voice consent for verification purposes.',
      showConsent: true,
    );
    if (result is Map && result.containsKey('vc')) {
      print('VC video path: ${result['vc']['videoPath']}');
    }
  } on PlatformException catch (e) {
    print('Voice Consent error: ${e.message}');
  }
}
```

---

### Flutter Feature: Video Session (Au10tix UI only)

```dart
import 'package:flutter/services.dart';
import 'package:sdk_vc_flutter/sdk_vc_flutter.dart';

Future<void> startVideoSession() async {
  try {
    final result = await SdkVcFlutter.startVideoSession(
      consentText: 'I consent to this video session for verification purposes.',
      showConsent: true,
      selfieDuration: 7.0,  // 4–30 seconds
      idDuration: 5.0,      // 4–30 seconds
    );
    if (result is Map && result.containsKey('vc')) {
      print('Video path: ${result['vc']['videoPath']}');
    }
  } on PlatformException catch (e) {
    print('Video Session error: ${e.message}');
  }
}
```

---

### Flutter Feature: ID Thickness (Au10tix UI only)

```dart
import 'package:flutter/services.dart';
import 'package:sdk_vc_flutter/sdk_vc_flutter.dart';

Future<void> startIDThickness() async {
  try {
    final result = await SdkVcFlutter.startIDThickness(
      consentText: 'I consent to capture images of my ID for thickness verification.',
      showConsent: true,
      frontDuration: 8.0,         // 1–15 seconds
      backDuration: 8.0,          // 1–15 seconds
      tiltedDuration: 8.0,        // 1–15 seconds
      instructionsDuration: 3.0,  // 1–6 seconds
    );
    if (result is Map && result.containsKey('vc')) {
      print('ID Thickness video: ${result['vc']['videoPath']}');
    }
  } on PlatformException catch (e) {
    print('ID Thickness error: ${e.message}');
  }
}
```

---

### Flutter — No Wrapper Minimal Example (Au10tix UI)

Reference `main.dart` showing SDC + PFL in Au10tix UI mode:

```dart
// lib/main.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sdk_sdc_flutter/sdk_sdc_flutter.dart';
import 'package:sdk_pfl_flutter/sdk_pfl_flutter.dart';
import 'screens/home_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Au10tix Flutter Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
      routes: {
        '/hub': (ctx) => const HubPage(),
      },
    );
  }
}

class HubPage extends StatelessWidget {
  const HubPage({super.key});

  Future<void> _startSDC(BuildContext context, {bool isFront = true}) async {
    await Permission.camera.request();
    if (!await Permission.camera.isGranted) return;
    try {
      await SdkSdcFlutter.startSDCUI(
        uiConfig: UIConfig(showIntroScreen: true, showCloseButton: true,
                           showPrimaryButton: true, canUpload: true),
        isFrontSide: isFront,
      );
    } on PlatformException catch (e) { print(e.message); }
  }

  Future<void> _startPFL() async {
    await [Permission.camera, Permission.microphone].request();
    if (!await Permission.camera.isGranted) return;
    try {
      await SdkPflFlutter.startPFLUI(
        uiConfig: UIConfig(showIntroScreen: true, showCloseButton: true,
                           showPrimaryButton: true),
      );
    } on PlatformException catch (e) { print(e.message); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Au10tix Demo')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: () => _startSDC(context, isFront: true),
              child: const Text('Capture ID Front (SDC)'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _startSDC(context, isFront: false),
              child: const Text('Capture ID Back (SDC)'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _startPFL,
              child: const Text('Face Liveness (PFL)'),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

### Flutter — Common Pitfalls

- **`sdk_core_flutter` is a transitive dependency — do NOT add it to `pubspec.yaml`.** Every feature package (`sdk_sdc_flutter`, `sdk_pfl_flutter`, etc.) pulls it in automatically. Adding it explicitly can cause version conflicts.
- **Always request camera permission before calling any SDK method.** `Au10tix.init()` does not trigger the permission prompt itself. Call `await Permission.camera.request()` first; add `Permission.microphone` for PFL, Voice Consent, Video Session, and ID Thickness.
- **Custom UI is only available for SDC, PFL, and POA.** NFC, Voice Consent, Video Session, and ID Thickness expose only `startUI`/`startVCUI`/`startVideoSession`/`startIDThickness` — there is no headless session mode for these features.
- **`stopSession()` must be called in `dispose()` for Custom UI mode.** `SdkSdcFlutter.stopSession()` and `SdkPflFlutter.stopSession()` release native camera resources. Omitting this causes camera leaks when the page is popped.
- **Do NOT call `stopSession()` when using Au10tix UI mode.** The SDK's built-in screens own the session lifecycle and stop it internally.
- **`Au10tixCameraView` requires a `featureHandlerFn` parameter — it cannot be null.** Pass `(_) {}` if you do not need the callback; omitting it causes a null assertion error at widget construction.
- **NFC on Android requires both `NFC-release.aar` and `NFC-UI-release.aar` in `android/app/libs/`.** These files are not on any public Maven repository; obtain them from your Au10tix engineer. Missing AAR files produce a `Failed to resolve` Gradle error.
- **`Au10tix.init()` is async and must complete before calling any feature method.** Calling `SdkSdcFlutter.startSDCUI()` before `init` completes throws `SDK not initialised`.
- **Local Classification models must be downloaded before use.** Call `await SdkSdcFlutter.downloadModels()` at app startup (e.g. after `Au10tix.init()`). Setting `localClassification: true` without downloaded models falls back to server classification silently, but pre-downloading avoids the first-capture delay.
- **(iOS) `flutter run` on a physical device can hang from a non-interactive/headless shell (CI, SSH, an AI coding agent).** Installing on a real device sometimes triggers a macOS "Allow Xcode automation" permission dialog that only a human clicking on the Mac's screen can dismiss — in a headless context it just stalls at "Installing and launching...". If that happens, build in **Profile** mode — `flutter build ios --profile` — then install and launch directly with Apple's device CLI, which doesn't need that permission: `xcrun devicectl list devices` to get the device UDID, then `xcrun devicectl device install app --device <udid> build/ios/iphoneos/Runner.app` followed by `xcrun devicectl device process launch --device <udid> <bundleId>`.
  > **Do NOT use a Debug build for this.** A Debug build ships no compiled Dart code — it needs a live JIT connection from the `flutter` tool to load the engine. Launched standalone via `devicectl` (bypassing `flutter run` entirely, which is the point of this workaround), it crashes immediately on launch with `Cannot create a FlutterEngine instance in debug mode without Flutter tooling or Xcode` (signal 11). Profile builds are AOT-compiled and run standalone. Because Profile becomes the effective signing target here, its build configuration in `project.pbxproj` needs the same `DEVELOPMENT_TEAM`/`CODE_SIGN_ENTITLEMENTS` as Debug and Release — see the mandatory step in the iOS Permissions section below.
- **(iOS) Flutter's real build output lives at `build/ios/iphoneos/Runner.app`** (or `build/ios/Debug-iphoneos/Runner.app` / `build/ios/Profile-iphoneos/Runner.app`) inside the project — already code-signed with the embedded provisioning profile. Don't go looking for it in Xcode's global `~/Library/Developer/Xcode/DerivedData/`; that location is keyed by a hash that can be stale, reused across unrelated projects that happen to share the `Runner` scheme name, or pruned by Xcode, so a `Runner.app` found there is not reliably the one you just built. **Exception:** if you had to force a provisioning refresh by invoking `xcodebuild -allowProvisioningUpdates` directly (see the NFC signing note below), that build's signed output lands in DerivedData's `Build/Products/<Config>-iphoneos/Runner.app` instead — verify with `codesign -dv <path>` (check `TeamIdentifier`) before installing it, rather than assuming the `build/ios/` copy is current.
- **(iOS, 4.8.0) App Attest capability is required for a Release/Distribution archive, or the archive will fail.** The native 4.8.0 SDK's Risk Detector reports App-Attest-dependent signals, which requires the app's App ID to have the App Attest capability enabled in the Apple Developer portal, and `ios/Runner/Runner.entitlements` to declare `com.apple.developer.devicecheck.appattest-environment` set to `development` (Apple Development signing) or `production` (Apple Distribution signing) — matching the code-signing identity. If Debug/Profile and Release use different signing identities, use a separate entitlements file per configuration, wired via `CODE_SIGN_ENTITLEMENTS` in `project.pbxproj`. Debug builds still run fine without this; a Release archive fails at build time with "Provisioning profile doesn't include the App Attest capability" if the capability isn't enabled and the profile regenerated afterward (enabling it on the App ID does not retroactively update already-issued profiles).
- **`Au10tix.analyzePotentialRisks()` (Risk Detector) is available on both iOS and Android** — returns `Future<List<String>>` of native SDK risk identifiers (jailbreak/root, emulator, debugger, VPN, proxy, screen capture, riskware, and on iOS, App Attest status, among others). Call it after `await Au10tix.init(...)` has completed so attestation-related checks are included. The exact set of string values differs slightly between iOS and Android — don't assume parity between platforms when branching on specific values.

---

## BACKEND: Workflow Token Generation

All platforms require a **workflow session token** issued by your backend. Never call this from the client directly — the endpoint requires server-side credentials.

### Request

```http
POST https://api.au10tix.com/workflow/v1/workflows/person/{templateId}
Authorization: Bearer <server_jwt>
Content-Type: application/json

{
  "serviceOptions": {
    "idv": { "enableComparison": true },
    "media": ["idFront", "idBack", "selfie"],
    "sdk": { "enable": true }
  },
  "workflowOptions": {},
  "identityType": "person",
  "authOptions": {
    "scopes": [
      "mobilesdk", "pfl", "sdc", "media",
      "ocs/scope:mobilesdk", "ocs/scope:secureme",
      "docreplay", "fec", "ocr",
      "workflow:beginProcessing"
    ]
  },
  "identity": {
    "firstName": "Jane",
    "lastName": "Doe"
  }
}
```

### Response structure

```json
{
  "sessionId": "abc-123",
  "response": {
    "session":      "<session_token>",
    "accessToken":  "<sdk_auth_token>",
    "assets":       { ... }
  }
}
```

Pass the **full JSON response string** to `Au10tix.init(workflowResponseJSON)`.

---

## BACKEND PROCESSING REFERENCE

Generate this code only when the user selects **Yes** in Step 3 (Capabilities).

```dart
import 'package:flutter/services.dart';
import 'package:sdk_core_flutter/sdk_core_flutter.dart';

Future<void> processWorkflow(BuildContext context) async {
  try {
    final result = await Au10tix.sendWorkflowRequest();
    if (result.containsKey('beKit')) {
      print('Backend result: ${result['beKit']}');
    }
  } on PlatformException catch (e) {
    print('Workflow processing error: ${e.message}');
  }
}
```

---

## QUICK-START CHECKLIST

```
[ ] flutter pub get completed successfully
[ ] ios/Podfile has both CocoaPods sources
[ ] pod install completed (run from ios/ directory)
[ ] android/app/build.gradle.kts: minSdk = 26 set
[ ] ios/Runner/Info.plist: NSCameraUsageDescription and other required keys added
[ ] android/app/src/main/AndroidManifest.xml: CAMERA permission added
[ ] NFC AAR files in android/app/libs/ (if using NFC — obtain from your Au10tix engineer)
[ ] ios/Runner/Runner.entitlements written and CODE_SIGN_ENTITLEMENTS set in project.pbxproj (if using NFC — wizard handles both automatically)
[ ] Backend workflow endpoint implemented
[ ] Workflow JSON passed to Au10tix.init()
[ ] Camera permission requested at runtime before SDK start
[ ] SDK initialised successfully (no errors in console)
[ ] At least one feature tested end-to-end on a real device
```

---

## SUPPORT

- **Integration issues:** Contact your Au10tix integration engineer
- **SDK releases:** Check the Au10tix private GitHub repository for changelogs
- **This reference file:** Update the feature code sections as new SDK versions are released