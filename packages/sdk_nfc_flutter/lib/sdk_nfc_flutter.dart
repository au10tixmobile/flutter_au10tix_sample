import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/services.dart';
import 'package:sdk_core_flutter/sdk_core_flutter.dart';
import 'package:sdk_core_flutter/ui_config.dart';

/// Scanner type for NFC sessions
enum NFCScannerType {
  /// MRZ (Machine Readable Zone) scanning - traditional passport scanning
  mrz,
  
  /// SDC (Smart Document Capture) - advanced document capture
  sdc,
}

/// Main NFC Flutter plugin class
class SdkNfcFlutter extends Au10tix {
  static const MethodChannel _channel = MethodChannel('sdk_nfc_flutter');
  static const EventChannel _streamChannel =
      EventChannel('sdk_nfc_flutter/stream');

  /// Start an NFC/Passport scanning session with camera preview
  ///
  /// [isID] - true for NFC scanning, false for general passport
  ///
  /// Returns a [NFCSessionResult] with scan results
  static Future<dynamic> startSession({bool isID = false}) async {
    developer.log('startSession called with isID: $isID',
        name: 'SdkNfcFlutter');
    try {
      final result =
          await _channel.invokeMethod('start_session', {'isID': isID});
      developer.log('startSession result: $result', name: 'SdkNfcFlutter');
      return result;
    } catch (e) {
      developer.log('startSession error: $e', name: 'SdkNfcFlutter');
      rethrow;
    }
  }

  /// Start NFC/Passport scanning with fullscreen UI
  ///
  /// [isID] - true for NFC scanning, false for general passport
  /// [uiConfig] - optional UI configuration
  /// [scannerType] - scanner type (mrz or sdc), defaults to mrz
  ///
  /// Returns a [NFCSessionResult] with scan results
  static Future<dynamic> startUI({
    UIConfig? uiConfig,
    bool isID = false,
    NFCScannerType scannerType = NFCScannerType.mrz,
  }) async {
    developer.log(
        'startUI called with isID: $isID, scannerType: $scannerType, uiConfig: $uiConfig',
        name: 'SdkNfcFlutter');
    try {
      final jsonConfig = jsonEncode(uiConfig);
      final result = await _channel.invokeMethod('start_ui', {
        'uiConfig': jsonConfig,
        'isID': isID,
        'scannerType': scannerType.name,
      });
      developer.log('startUI result: $result', name: 'SdkNfcFlutter');
      return result;
    } catch (e) {
      developer.log('startUI error: $e', name: 'SdkNfcFlutter');
      rethrow;
    }
  }

  /// Stop the current scanning session
  static void stopSession() {
    developer.log('stopSession called', name: 'SdkNfcFlutter');
    _channel.invokeMethod('stop_session');
  }

  /// Check if NFC is available on this device
  ///
  /// Returns true if the device supports NFC and it's available,
  /// false otherwise. Should be called before attempting to start
  /// an NFC session.
  static Future<bool> isNfcAvailable() async {
    developer.log('isNfcAvailable called', name: 'SdkNfcFlutter');
    try {
      final result = await _channel.invokeMethod('is_nfc_available');
      developer.log('isNfcAvailable result: $result', name: 'SdkNfcFlutter');
      return result as bool;
    } catch (e) {
      developer.log('isNfcAvailable error: $e', name: 'SdkNfcFlutter');
      return false;
    }
  }

  /// Resume NFC scanning if it was paused
  ///
  /// This is typically called when NFC scan wasn't completed
  /// and needs to be resumed for passport scanning
  static Future<dynamic> resumeNfcScan() async {
    developer.log('resumeNfcScan called', name: 'SdkNfcFlutter');
    try {
      final result = await _channel.invokeMethod('resume_nfc_scan');
      developer.log('resumeNfcScan result: $result', name: 'SdkNfcFlutter');
      return result;
    } catch (e) {
      developer.log('resumeNfcScan error: $e', name: 'SdkNfcFlutter');
      rethrow;
    }
  }

  /// Get stream of NFC scanning updates
  ///
  /// Returns a stream of updates during NFC scanning process
  static Stream<dynamic> streamNfcUpdates() {
    developer.log('streamNfcUpdates called', name: 'SdkNfcFlutter');
    return _streamChannel.receiveBroadcastStream().map((event) {
      developer.log('NFC update received: $event', name: 'SdkNfcFlutter');
      return event;
    });
  }

  /// Get NFC status text updates during scanning
  static Future<String> getNfcTextUpdates(event, [bool isFinal = false]) async {
    developer.log(
        'getNfcTextUpdates called with event: $event, isFinal: $isFinal',
        name: 'SdkNfcFlutter');

    // Enhanced debugging to see exact event structure
    developer.log('Event keys: ${event?.keys?.toList()}',
        name: 'SdkNfcFlutter');
    developer.log('Event nfc data: ${event['nfc']}', name: 'SdkNfcFlutter');
    developer.log('Event passport data: ${event['passport']}',
        name: 'SdkNfcFlutter');

    final status = event['nfc']?['status'] ?? event['passport']?['status'] ?? 0;
    developer.log(
        'Status extracted from event: $status (type: ${status.runtimeType})',
        name: 'SdkNfcFlutter');

    // Special case for final NFC status
    if (isFinal && status == NFCStatus.searchingNfc) {
      return 'NFC Completed';
    }

    // Get status text from native (cached for performance)
    final statusText = await NFCStatus.getStatusText(status);
    developer.log('Status text resolved to: $statusText',
        name: 'SdkNfcFlutter');

    return statusText;
  }
}

/// NFC status constants for different stages
///
/// Status text is fetched from the native NfcStatusMapper (Kotlin/Android)
/// ensuring a single source of truth with no duplication.
class NFCStatus {
  static const MethodChannel _channel = MethodChannel('sdk_nfc_flutter');

  static const int searchingMrz = 0;
  static const int searchingNfc = 1;
  static const int authenticating = 2;
  static const int extractingDg1 = 3;
  static const int extractingDg2 = 4;
  static const int extractingDg7 = 5;
  static const int extractingDg11 = 6;
  static const int extractingDg12 = 7;
  static const int extractingDg13 = 8;
  static const int chipAuthentication = 9;

  // Cache for status text to avoid repeated platform channel calls
  static final Map<int, String> _statusTextCache = {};

  /// Get status text from native platform (single source of truth)
  ///
  /// This method fetches status text from the native NfcStatusMapper,
  /// ensuring consistency and eliminating duplication.
  /// Results are cached for performance.
  static Future<String> getStatusText(int status) async {
    // Check cache first
    if (_statusTextCache.containsKey(status)) {
      return _statusTextCache[status]!;
    }

    try {
      final result =
          await _channel.invokeMethod('getStatusText', {'status': status});
      final statusText = result as String;

      // Cache the result
      _statusTextCache[status] = statusText;

      return statusText;
    } catch (e) {
      developer.log('Failed to get status text from native: $e',
          name: 'NFCStatus');
      // Fallback for unknown status
      return "Processing...";
    }
  }

  /// Clear the status text cache (useful for testing or locale changes)
  static void clearCache() {
    _statusTextCache.clear();
  }
}

/// NFC scanning result data
class NFCSessionResult {
  final bool success;
  final String? imagePath;
  final String? croppedFilePath;
  final bool nfcScanned;
  final String? message;
  final String? errorMessage;

  NFCSessionResult({
    required this.success,
    this.imagePath,
    this.croppedFilePath,
    this.nfcScanned = false,
    this.message,
    this.errorMessage,
  });

  factory NFCSessionResult.fromMap(Map<String, dynamic> map) {
    final nfcData = map['passport'] ?? map['nfc'] ?? map;
    return NFCSessionResult(
      success: (nfcData['status'] as int?) == 200,
      imagePath: nfcData['imagePath'] as String?,
      croppedFilePath: nfcData['croppedFilePath'] as String?,
      nfcScanned: nfcData['nfcScanned'] as bool? ?? false,
      message: nfcData['message'] as String?,
      errorMessage: nfcData['error'] as String?,
    );
  }
}

/// NFC update data during scanning
class NFCUpdateData {
  final int status;
  final String statusText;
  final bool isSearchingNfc;

  NFCUpdateData({
    required this.status,
    required this.statusText,
    required this.isSearchingNfc,
  });

  /// Create NFCUpdateData from map (async to fetch status text from native)
  static Future<NFCUpdateData> fromMap(Map<String, dynamic> map) async {
    final nfcData = map['passport'] ?? map['nfc'] ?? map;
    final status = nfcData['status'] as int? ?? 0;
    final statusText = await NFCStatus.getStatusText(status);

    return NFCUpdateData(
      status: status,
      statusText: statusText,
      isSearchingNfc: status == NFCStatus.searchingNfc,
    );
  }

  /// Create NFCUpdateData synchronously with default status text
  /// Use this when you need immediate creation and will fetch status text separately
  factory NFCUpdateData.fromMapSync(Map<String, dynamic> map) {
    final nfcData = map['passport'] ?? map['nfc'] ?? map;
    final status = nfcData['status'] as int? ?? 0;

    return NFCUpdateData(
      status: status,
      statusText: "Processing...", // Will be replaced by actual text if needed
      isSearchingNfc: status == NFCStatus.searchingNfc,
    );
  }
}
