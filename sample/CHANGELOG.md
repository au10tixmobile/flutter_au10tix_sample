## 4.7.3
 - Updated Au10tix Flutter SDK dependencies to 4.7.3.
 - Fixed iOS `startSDCUI` and `startPFLUI` returning incomplete results (missing `status`/`imagePath`/`croppedFilePath` and, for PFL, the entire final liveness result).

## 4.7.0
 - Updated Au10tix Flutter SDK dependencies to 4.7.0, which brings support for Au10tix SDK 4.7.0 on Android and iOS.
 - Added NFC, Voice Consent, Video Session, and ID Thickness flows to the example app.
 - Added Suspicious Behavior Detection toggle — enables or disables suspicious behavior analysis during PFL and SDC sessions.

## 2.4.0
 - Update Au10tix SDK support to 4.6.0 for Android and iOS.

## 2.3.5
 - Update Au10tix SDK support to 4.5.0 for Android and iOS.
 - Updated configurations to fit latest flutter requirements.

## 2.1.0

- Update Au10tix SDK support to 4.2.0 for Android and iOS.
  - This version provides support (in addition to already supported Au10tix101 workflow) to Workflows: 34, 500, 502 and 510.
- Support of Front End Classification (FEC) feature.

## 2.0.0

- Update Au10tix SDK support to 4.0.0 for iOS, Android 4.0.0.
  - This is a new major version for the native SDK that now works with Au10tix workflows. This requires a change in the initiation process, see [here](https://github.com/au10tixmobile/flutter_au10tix_sample/tree/main?tab=readme-ov-file#preparing-the-sdk).
- iOS assets are now managed differently, see [here](https://github.com/au10tixmobile/flutter_au10tix_sample/tree/main?tab=readme-ov-file#asset-management-ios-only).

## 1.3.0

- Update Au10tix SDK support to 3.26.0 for iOS, Android 3.7.2.
- Added support for the following features:
  - POA & POA UI
  - Front End Classification
  - UI Compoenent configurations
  - BE Kit

## 1.2.1

- Update Au10tix SDK support to 3.22.0 for iOS, Android 3.5.0.
