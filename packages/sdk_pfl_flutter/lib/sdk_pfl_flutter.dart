import 'dart:async';
// ignore_for_file: constant_identifier_names
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:sdk_core_flutter/sdk_core_flutter.dart';

class SdkPflFlutter extends Au10tix {
  static const MethodChannel _channel = MethodChannel('sdk_pfl_flutter');
  static const EventChannel _streamChannel =
      EventChannel('sdk_pfl_flutter/stream');

  static Future<dynamic> startPFL({bool isF2F = false, bool enableMicrophone = true, SuspiciousBehaviorConfig? suspiciousBehaviorConfig}) async {
    final configMap = suspiciousBehaviorConfig?.toMap();
    return await _channel.invokeMethod('start_session', {
      'isF2F': isF2F, 
      'enableMicrophone': enableMicrophone,
      'suspiciousBehaviorConfig': configMap
    });
  }

  static Stream<dynamic> streamPFLUpdates() {
    return _streamChannel.receiveBroadcastStream();
  }

  static Future<dynamic> onCaptureClicked() async {
    return await _channel.invokeMethod('capture');
  }

  static void stopSession() {
    _channel.invokeMethod('stop_session');
  }

  static Future<dynamic> validateLiveness() async {
    return await _channel.invokeMethod('validate');
    //todo: need formatting for validation details
  }

  static Future<dynamic> startPFLUI(
      {UIConfig? uiConfig, bool isF2F = false, bool enableMicrophone = true, SuspiciousBehaviorConfig? suspiciousBehaviorConfig}) async {
    final configMap = suspiciousBehaviorConfig?.toMap();
    final jsonConfig = jsonEncode(uiConfig);
    return await _channel
        .invokeMethod('start_ui', {
          'uiConfig': jsonConfig, 
          'isF2F': isF2F, 
          'enableMicrophone': enableMicrophone,
          'suspiciousBehaviorConfig': configMap
        });
  }

  static String getPFLTextUpdates(event) {
    String msg = "";
    switch (event['pfl']['status']) {
      case ERROR_HOLD_DEVICE_STEADY:
        msg = "Hold device steady";
        break;
      case ERROR_FACE_TOO_CLOSE:
        msg = "Face too close";
        break;
      case ERROR_FACE_TOO_FAR:
        msg = "Face too far";
        break;
      case ERROR_HOLD_DEVICE_STRAIGHT:
        msg = "Hold device straight";
        break;
      case ERROR_MULTIPLE_FACES_DETECTED:
        msg = "Multiple faces detected";
        break;
      case ERROR_NO_FACE_DETECTED:
        msg = "No face detected";
        break;
      case ERROR_FACE_TOO_CLOSE_TO_BOTTOM:
      case ERROR_FACE_TOO_CLOSE_TO_TOP:
      case ERROR_FACE_TOO_CLOSE_TO_LEFT:
      case ERROR_FACE_TOO_CLOSE_TO_RIGHT:
        msg = "Face not in center";
        break;
      case HOLD_STEADY:
        msg = "Hold still";
        break;
      case RECORDING_STARTED:
        msg = "Recording started";
        break;
      case USER_INTERRUPTED:
      case RECORDING_ENDED:
      case ERROR_FACE_ANGLE_TOO_LARGE:
      case ERROR_FACE_CROPPED:
      case ERROR_FACE_TOO_CLOSE_TO_BORDER:
      case ERROR_FAILED_ALL_RETRIES:
      case ERROR_INTERNAL:
      default:
        msg = "Fill the frame with your face";
        break;
    }
    return msg;
  }

  static const int RECORDING_STARTED = 9;
  static const int USER_INTERRUPTED = 12;
  static const int RECORDING_ENDED = 13;
  static const int HOLD_STEADY = 200;
  static const int ERROR_INTERNAL = 300;
  static const int ERROR_HOLD_DEVICE_STRAIGHT = 301;
  static const int ERROR_NO_FACE_DETECTED = 302;
  static const int ERROR_MULTIPLE_FACES_DETECTED = 303;
  static const int ERROR_FACE_TOO_FAR = 304;
  static const int ERROR_FACE_TOO_CLOSE = 305;
  static const int ERROR_HOLD_DEVICE_STEADY = 306;
  static const int ERROR_FAILED_ALL_RETRIES = 307;
  static const int ERROR_FACE_TOO_CLOSE_TO_BORDER = 309;
  static const int ERROR_FACE_TOO_CLOSE_TO_RIGHT = 310;
  static const int ERROR_FACE_TOO_CLOSE_TO_LEFT = 311;
  static const int ERROR_FACE_TOO_CLOSE_TO_TOP = 312;
  static const int ERROR_FACE_TOO_CLOSE_TO_BOTTOM = 313;
  static const int ERROR_FACE_CROPPED = 314;
  static const int ERROR_FACE_ANGLE_TOO_LARGE = 315;
  static const int ERROR_FACE_IS_OCCLUDED = 316;
  static const int ERROR_FAILED_TO_READ_IMAGE = 317;
  static const int ERROR_FAILED_TO_WRITE_IMAGE = 318;
  static const int ERROR_FAILED_TO_READ_MODEL = 319;
  static const int ERROR_FAILED_TO_ALLOCATE = 320;
  static const int ERROR_INVALID_CONFIG = 321;
  static const int ERROR_NO_SUCH_OBJECT_IN_BUILD = 322;
  static const int ERROR_FAILED_TO_PREPROCESS_IMAGE_WHILE_PREDICT = 323;
  static const int ERROR_FAILED_TO_PREPROCESS_IMAGE_WHILE_DETECT = 324;
  static const int ERROR_FAILED_TO_PREDICT_LANDMARKS = 325;
  static const int ERROR_INVALID_FUSE_MODE = 326;
  static const int ERROR_NULLPTR = 327;
  static const int ERROR_LICENSE_ERROR = 328;
  static const int ERROR_INVALID_META = 329;
  static const int ERROR_UNKNOWN = 330;
}
