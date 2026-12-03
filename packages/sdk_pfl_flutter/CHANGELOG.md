## 4.8.0

- Update Au10tix iOS SDK dependencies to 4.8.0
- iOS: Passive Face Liveness can now additionally record the raw camera stream, configured via OCS ("should record camera"), independent of and alongside the existing screen recording ("should record screen")
- iOS: Fixed the session recording file being unavailable in the stop callback, which could cause liveness uploads to fail

## 4.7.3

- Update Au10tix iOS SDK dependencies to 4.7.1
- Fixed iOS `startPFLUI` returning an incomplete result — `status`/`imagePath` on capture, and the entire final liveness result (`status`/`details`/`result: {probability, quality, score}`), were missing from the UI flow

## 4.7.0

- Update Au10tix iOS & Android SDK dependencies to 4.7.0

## 2.4.0

- Update Au10tix iOS & Android SDK dependencies to 4.6.0

## 2.3.5

- Flutter SDK code improvement.

## 2.3.4

- Update Au10tix iOS & Android SDK dependencies to 4.5.0
- Update `sdk_core_flutter` dependency to ^2.3.4.
- Bug fix - Android PFL non-UI component screen recording fixed
- Update Dart SDK constraint to ">=2.18.0 <4.0.0".
- Update Flutter SDK constraint to ">=3.0.0".
- Update `flutter_lints` dev dependency to ^5.0.0.

## 2.1.0

- Update Au10tix SDK support to 4.2.0 for Android and iOS.
  - This version provides support (in addition to already supported Au10tix101 workflow) to workflow Au10tix34.

## 2.0.0

- Update Au10tix SDK support to 4.0.0 (new major version) for Android and iOS.
  - This update requires working with Au10tix workflows, currently supporting workflow Au10tix101.

## 1.3.5

- UI Config bug fix

## 1.3.4

- Update Au10tix SDK support to 3.26.0 for iOS, Android 3.7.2.
- Added support for the following features:
  - UI Compoenent configurations

## 1.3.1

- Update Au10tix SDK support to 3.22.0 for iOS.

## 1.3.0

- Support flutter SDK > 3 for custom UI.
- Update Au10tix SDK support to 3.5.0 for Android, and 3.22.0 for iOS.

## 1.2.1

Reduce the min SDK to 21 for Android

## 1.1.2

Fix the UI Component to return the image path

## 1.1.1

Limit the sub dependencies to the same pod version number 3.9.0

## 1.1.0

Added PFL UI Component support and sample

## 1.0.0+1

Updated read.me and samples

## 1.0.0

First version of the flutter plugin PFL package.
This package is based on the core package and allows users to build their own UI/UX for PFL in flutter, including, auto and manual selfie capturing and sending to liveness validation.
