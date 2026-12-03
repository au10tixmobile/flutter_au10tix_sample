import 'dart:async';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sdk_core_flutter/sdk_core_flutter.dart';

class SdkSdcFlutter extends Au10tix {
  static const MethodChannel _channel = MethodChannel('sdk_sdc_flutter');
  static const EventChannel _streamChannel =
      EventChannel('sdk_sdc_flutter/stream');

  static Future<dynamic> startSDC({bool isFrontSide = true, SuspiciousBehaviorConfig? suspiciousBehaviorConfig, bool localClassification = false}) async {
    final configMap = suspiciousBehaviorConfig?.toMap();
    return await _channel.invokeMethod(
        'start_session', {
          'isFrontSide': isFrontSide, 
          'isPOA': false, 
          'suspiciousBehaviorConfig': configMap,
		  'localClassification': localClassification
        });
  }

  static Future<dynamic> startPOA() async {
    return await _channel.invokeMethod('start_session', {'isPOA': true});
  }

  static void stopSession() {
    _channel.invokeMethod('stop_session');
  }

  static Stream<dynamic> streamSdkUpdates() {
    return _streamChannel.receiveBroadcastStream();
  }

  static Future<dynamic> onCaptureClicked({bool isPOA = false}) async {
    return await _channel.invokeMethod('capture', {'isPOA': isPOA});
  }

  static Future<dynamic> onUploadClicked({bool isPOA = false}) async {
    final imagePath = await Au10tix.getImageFromGallery();
    return await _channel
        .invokeMethod('upload', {'imagePath': imagePath, 'isPOA': isPOA});
  }

  static Future<dynamic> startSDCUI(
      {UIConfig? uiConfig, bool isFrontSide = true, SuspiciousBehaviorConfig? suspiciousBehaviorConfig, bool localClassification = false}) async {
    final jsonConfig = jsonEncode(uiConfig);
    final configMap = suspiciousBehaviorConfig?.toMap();
    return await _channel.invokeMethod('start_ui',
        {
          'uiConfig': jsonConfig, 
          'isFrontSide': isFrontSide, 
          'isPOA': false, 
          'suspiciousBehaviorConfig': configMap,
          'localClassification': localClassification
        });
  }

  static Future<dynamic> startPOAUI({UIConfig? uiConfig}) async {
    final jsonConfig = jsonEncode(uiConfig);
    return await _channel
        .invokeMethod('start_ui', {'uiConfig': jsonConfig, 'isPOA': true});
  }

  static Future<dynamic> performFEC(String imagePath) async {
    return await _channel.invokeMethod('fec', {'imagePath': imagePath});
  }

  static String getSDCTextUpdates(event, [bool isFinal = false]) {
    String sdcMsg = "";
    switch (event['sdc']['status']) {
      case 0:
        sdcMsg = 'Bad Image Quality';
        break;
      case 1:
        sdcMsg = isFinal ? 'Good ID' : 'Hold Steady';
        break;
      case 2:
        sdcMsg = 'No ID Detected';
        break;
      case 10:
        sdcMsg = 'Image Too Far';
        break;
      case 11:
        sdcMsg = 'Image Too Close';
        break;
      case 12:
        sdcMsg = 'Image Outside of Frame';
        break;
      default:
        sdcMsg = 'No ID Detected';
    }
    return sdcMsg;
  }

  static String getPOATextUpdates(event, [bool isFinal = false]) {
    String poaMsg = "";
    switch (event['poa']['status']) {
      case 0:
        poaMsg = 'Bad Image Quality';
        break;
      case 1:
        poaMsg = isFinal ? 'Good Image' : 'Hold Steady';
        break;
      case 2:
        poaMsg = 'No Document Detected';
        break;
      default:
        poaMsg = 'No Image Detected';
    }
    return poaMsg;
  }

  // Local Classification Management Methods

  /// Deletes all downloaded classification models
  static Future<dynamic> deleteModels() async {
    return await _channel.invokeMethod('delete_models');
  }

  /// Warms up the classification manager (prepares it for use)
  static Future<dynamic> warmupClassificationManager() async {
    return await _channel.invokeMethod('warmup_classification_manager');
  }

  /// Downloads classification models for local processing
  static Future<dynamic> downloadModels() async {
    return await _channel.invokeMethod('download_models');
  }

  /// Checks if classification models are downloaded
  static Future<bool> areModelsDownloaded() async {
    final result = await _channel.invokeMethod('are_models_downloaded');
    return result['downloaded'] ?? false;
  }

  /// Gets the current action state of model management
  /// Returns: Au10tixFileManagementState enum
  /// - available (0)
  /// - downloading (1)
  /// - deleting (2)
  /// - warmingUp (3)
  /// - updating (4)
  static Future<int> modelsActionState() async {
    final result = await _channel.invokeMethod('models_action_state');
    return result['state'] ?? 0;
  }

  /// Gets the availability status of individual models
  /// Returns: Map where values are Au10tixModelStatus enum
  /// - downloaded (0)
  /// - missing (1)
  static Future<Map<String, int>> modelsAvailabilityStatus() async {
    final result = await _channel.invokeMethod('models_availability_status');
    final status = result['status'] as Map<Object?, Object?>;
    return status.map((key, value) => MapEntry(key.toString(), value as int));
  }

  /// Sets whether to provide additional feedback during local classification
  static Future<dynamic> withAdditionalFeedback(bool enabled) async {
    return await _channel
        .invokeMethod('with_additional_feedback', {'enabled': enabled});
  }
}
