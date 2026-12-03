import 'dart:async';
import 'dart:io';
import 'dart:typed_data'; // ignore: unnecessary_import
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

export 'camera_view.dart';
export 'ui_config.dart';
export 'suspicious_behavior_config.dart';

class Au10tix {
  static const MethodChannel _channel = MethodChannel('com.au10tix.fluttersdk');

  /// This method initializes the SDK. sdkData = JSON string response from workflow creation.
  static Future<Map<dynamic, dynamic>> init(String workflowData) async =>
      await _channel.invokeMethod('init', {'workflowData': workflowData});

  static Future<Map<dynamic, dynamic>> sendWorkflowRequest() async =>
      await _channel.invokeMethod('send_request');

  static Future<String?> getImageFromGallery() async {
    ImagePicker picker = ImagePicker();
    XFile? image = await picker.pickImage(source: ImageSource.gallery);
    return image?.path;
  }

  static Future<void> destroy() async => await _channel.invokeMethod('destroy');

  static Future<bool> isOfflineMode() async =>
      await _channel.invokeMethod('isOfflineMode');

  static Future<bool> isPrepared() async =>
      await _channel.invokeMethod('isPrepared');

  static Future<void> clearCache() async =>
      await _channel.invokeMethod('clearCache');

  static Future<void> clearDynamicAssetsCache() async =>
      await _channel.invokeMethod('clearDynamicAssetsCache');

  static Future<String?> getSessionId() async =>
      await _channel.invokeMethod('getSessionId');

  static Future<String?> getNativeSdkVersion() async =>
      await _channel.invokeMethod('getNativeSdkVersion');

  static Future<List<String>> analyzePotentialRisks() async {
    final result = await _channel.invokeMethod('analyzePotentialRisks');
    return List<String>.from(result);
  }

  /// Updates photo for comparison. Converts image to Data on iOS and Bitmap on Android.
  /// [imagePath] - Path to the image file to be used for comparison
  static Future<Map<dynamic, dynamic>> updatePhotoForComparison(
      String imagePath) async {
    try {
      final File imageFile = File(imagePath);
      final Uint8List imageBytes = await imageFile.readAsBytes();

      return await _channel.invokeMethod('updatePhotoForComparison', {
        'imageBytes': imageBytes,
        'imagePath': imagePath,
      });
    } catch (e) {
      throw PlatformException(
        code: 'IMAGE_PROCESSING_ERROR',
        message: 'Failed to process image: $e',
      );
    }
  }
}
