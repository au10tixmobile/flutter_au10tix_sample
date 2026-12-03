import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sdk_core_flutter/sdk_core_flutter.dart';
import 'package:sdk_core_flutter/ui_config.dart';

export 'package:sdk_core_flutter/sdk_core_flutter.dart';
export 'package:sdk_core_flutter/ui_config.dart';

class SdkVcFlutter extends Au10tix {
  static const MethodChannel _channel = MethodChannel('sdk_vc_flutter');

  /// Starts Voice Consent UI
  /// 
  /// Parameters:
  /// - [uiConfig]: UI configuration
  /// - [vcSessionTime]: Duration for the voice consent recording (5-30 seconds, default 20)
  /// - [consentText]: Optional text to display to the user
  /// 
  /// Throws:
  /// - [PlatformException] if the native platform call fails
  static Future<dynamic> startVCUI({
    UIConfig? uiConfig,
    double? vcSessionTime,
    String? consentText,
    bool? showConsent,
  }) async {
    try {
      final jsonConfig = uiConfig != null ? jsonEncode(uiConfig) : null;
      return await _channel.invokeMethod('start_ui', {
        'uiConfig': jsonConfig,
        'vcSessionTime': vcSessionTime,
        'consentText': consentText,
        'showConsent': showConsent,
      });
    } on PlatformException catch (e) {
      throw PlatformException(
        code: e.code,
        message: 'Failed to start Voice Consent UI: ${e.message}',
        details: e.details,
      );
    }
  }

  /// Starts Video Session UI
  /// 
  /// Parameters:
  /// - [consentText]: Optional text to display to the user
  /// - [selfieDuration]: Duration for selfie recording (4-30 seconds, default 7)
  /// - [idDuration]: Duration for ID recording (4-30 seconds, default 5)
  /// 
  /// Throws:
  /// - [PlatformException] if the native platform call fails
  static Future<dynamic> startVideoSession({
    String? consentText,
    bool? showConsent,
    double? selfieDuration,
    double? idDuration,
  }) async {
    try {
      return await _channel.invokeMethod('start_video_session', {
        'consentText': consentText,
        'showConsent': showConsent,
        'selfieDuration': selfieDuration,
        'idDuration': idDuration,
      });
    } on PlatformException catch (e) {
      throw PlatformException(
        code: e.code,
        message: 'Failed to start Video Session: ${e.message}',
        details: e.details,
      );
    }
  }

  /// Starts ID Thickness UI
  /// 
  /// Parameters:
  /// - [consentText]: Optional text to display to the user
  /// - [showConsent]: Whether to show consent dialog
  /// - [frontDuration]: Duration for front capture (1-15 seconds, default 8)
  /// - [backDuration]: Duration for back capture (1-15 seconds, default 8)
  /// - [tiltedDuration]: Duration for tilted capture (1-15 seconds, default 8)
  /// - [instructionsDuration]: Duration for instructions display (1-6 seconds, default 3)
  /// 
  /// Throws:
  /// - [PlatformException] if the native platform call fails
  static Future<dynamic> startIDThickness({
    String? consentText,
    bool? showConsent,
    double? frontDuration,
    double? backDuration,
    double? tiltedDuration,
    double? instructionsDuration,
  }) async {
    try {
      return await _channel.invokeMethod('start_id_thickness', {
        'consentText': consentText,
        'showConsent': showConsent,
        'frontDuration': frontDuration,
        'backDuration': backDuration,
        'tiltedDuration': tiltedDuration,
        'instructionsDuration': instructionsDuration,
      });
    } on PlatformException catch (e) {
      throw PlatformException(
        code: e.code,
        message: 'Failed to start ID Thickness: ${e.message}',
        details: e.details,
      );
    }
  }
}
