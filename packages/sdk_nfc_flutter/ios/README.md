# iOS Support for sdk_nfc_flutter

This document outlines the iOS implementation for the Au10tix NFC Flutter SDK.

## Overview

The iOS implementation integrates with Au10tix's native iOS NFC SDK (`Au10tixNFCPassportKit` and `Au10tixNFCPassportUI`) to provide NFC and passport scanning capabilities. The structure mirrors the Android implementation to ensure consistency across platforms.

## File Structure

```
ios/
├── Classes/
│   ├── SdkNfcFlutterPlugin.swift      # Main plugin class handling method channels
│   ├── NFCSDKHelper.swift              # Au10tix NFCPassportSession wrapper
│   ├── NFCUIViewController.swift       # UI controller with camera preview
│   └── NfcStatusMapper.swift           # Status code to text/progress mapping
└── sdk_nfc_flutter.podspec             # CocoaPods specification
```

## Key Components

### 1. SdkNfcFlutterPlugin.swift
- Main plugin entry point registered with Flutter
- Handles method channel calls: `start_session`, `start_ui`, `stop_session`, `resume_nfc_scan`, `getStatusText`
- Manages event channels for streaming NFC updates
- Coordinates between Flutter and native iOS code
- Extracts `isID` parameter only for result key naming (matching Android API)

### 2. NFCSDKHelper.swift
- Wraps Au10tix `NFCPassportSession` API
- Implements `NFCPassportSessionDelegate` to handle session callbacks
- Manages MRZ scanning and NFC chip reading
- Sends progress updates via event channel
- Converts Au10tix `PassportInformation` to Flutter-compatible results
- Platform-agnostic: iOS NFC SDK handles both passports and ID cards identically

### 3. NFCUIViewController.swift
- Provides fullscreen UI with camera preview for MRZ detection
- Integrates directly with Au10tix `NFCPassportSession`
- Displays real-time extraction progress
- Handles UI customization via JSON config
- Manages user cancellation and error states

### 4. NfcStatusMapper.swift
- Maps NFC status codes to human-readable text
- Provides progress percentages for each status
- Ensures consistency with Android implementation

## Dependencies

The plugin depends on:
- `Au10tixNFCPassportKit` (4.7.0) - Core NFC functionality
- `Au10tixNFCPassportUI` (4.7.0) - UI components
- `sdk_core_flutter` - Au10tix core Flutter SDK

## Required Configuration

### Info.plist

Add the following keys to your app's `Info.plist`:

```xml
<key>NFCReaderUsageDescription</key>
<string>This app needs access to NFC to scan passports and ID documents</string>

<key>com.apple.developer.nfc.readersession.formats</key>
<array>
    <string>TAG</string>
</array>

<!-- Passport application identifier -->
<key>com.apple.developer.nfc.readersession.iso7816.select-identifiers</key>
<array>
    <string>A0000002471001</string>
</array>
```

### Entitlements

Ensure your app has the NFC Tag Reading capability enabled:

1. In Xcode, select your project
2. Go to "Signing & Capabilities"
3. Click "+ Capability"
4. Add "Near Field Communication Tag Reading"

## Au10tix SDK Integration

The iOS implementation uses the Au10tix `NFCPassportSession` which integrates with `Au10tix.shared` for authentication. **The SDK must be initialized using `Au10tix.init(token)` before starting any NFC sessions.**

### Authentication Flow

1. Flutter app calls `Au10tix.init(token)` via `sdk_core_flutter`
2. Token is stored in `Au10tix.shared` singleton
3. When NFC session starts, `NFCPassportSession` uses `Au10tix.shared` internally
4. No need to pass token to individual NFC method calls

This matches the Android implementation where the token is managed centrally by the SDK core.

## Method Channel API

### Methods

| Method | Parameters | Returns | Description |
|--------|------------|---------|-------------|
| `start_session` | `isID: Bool` | `NFCSessionResult` | Start NFC session with camera preview (requires `Au10tix.init()` first). `isID` is used only for result key naming. |
| `start_ui` | `isID: Bool`, `uiConfig: String?` | `NFCSessionResult` | Start fullscreen NFC UI (requires `Au10tix.init()` first). `isID` is used only for result key naming. |
| `stop_session` | - | Status message | Stop current session |
| `resume_nfc_scan` | - | Status message | Resume paused NFC scan |
| `getStatusText` | `status: Int` | `String` | Get text for status code |

**Note**: The `isID` parameter (passport vs ID card) is maintained for cross-platform API compatibility but doesn't affect iOS NFC functionality. The iOS Au10tix NFC SDK reads NFC chips identically for both document types.

### Event Channel

Stream channel: `sdk_nfc_flutter/stream`

Sends updates during scanning:
```json
{
  "nfc": {
    "status": 103,
    "progress": 30,
    "timestamp": 1234567890
  }
}
```

## Session Result Data

The `NFCSessionResult` includes:

- `isNfcScanned` - Boolean indicating successful scan
- `imagePath` - Path to captured passport frame image
- `croppedImagePath` - Path to extracted passport photo
- `bacKey` - The MRZ used as BAC key
- `mrzData` - Full MRZ string
- `documentNumber` - Passport/ID number
- `personalData` - JSON string with all extracted fields:
  - firstName, lastName
  - dateOfBirth, documentExpiryDate
  - gender, nationality
  - issuingAuthority, personalNumber

## NFC Status Codes

| Code | Description | Progress |
|------|-------------|----------|
| 100 | Gathering MRZ fields | 5% |
| 101 | Waiting for Passport | 10% |
| 102 | Authenticating the Passport | 20% |
| 103 | Extracting DG1 | 30% |
| 104 | Extracting DG2 | 40% |
| 105 | Extracting DG7 | 90% |
| 106 | Extracting DG11 | 50% |
| 107 | Extracting DG12 | 60% |
| 108 | Extracting DG13 | 70% |
| 109 | Authenticating the NFC chip | 100% |

## Testing

### Device Requirements
- iPhone 7 or later (NFC capability required)
- iOS 13.0 or later
- Physical device (NFC not available in simulator)
- Valid Au10tix SDK token

### Test Passport
Use a real e-passport for testing NFC functionality

## Error Handling

The implementation handles various error scenarios:

- **Device Incompatibility**: NFC not available
- **Session Timeout**: Automatic timeout after configured duration
- **Token Expiration**: SDK token expired
- **NFC Extraction Failed**: Chip reading errors
- **MRZ Detection Error**: Cannot detect or validate MRZ
- **User Cancellation**: User cancelled the session

## Session Flow

1. **Initialization**: Create `NFCPassportSession` with token
2. **Camera Preview**: Display camera for MRZ detection
3. **MRZ Scanning**: Automatic MRZ detection in camera frames
4. **NFC Reading**: Automatic chip reading after MRZ detection
5. **Data Extraction**: Progressive extraction of data groups (DG1, DG2, etc.)
6. **Completion**: Return `PassportInformation` with all extracted data

## Known Limitations

1. **Simulator**: NFC functionality is not available in iOS Simulator
2. **Background Scanning**: NFC sessions must be initiated by user action
3. **Session Timeout**: iOS limits NFC session duration to 60 seconds
4. **Camera Permission**: Requires camera permission for MRZ scanning

## Support

For questions or issues related to iOS implementation:
- Check the Au10tix iOS SDK documentation
- Review the Android implementation for reference
- Contact Au10tix support for SDK-specific questions

## License

Same as the main sdk_nfc_flutter package.
