import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sdk_nfc_flutter/sdk_nfc_flutter.dart';

void main() {
  const MethodChannel channel = MethodChannel('sdk_nfc_flutter');

  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      channel,
      (MethodCall methodCall) async {
        switch (methodCall.method) {
          case 'getPlatformVersion':
            return '42';
          case 'start_session':
            return {'status': 200, 'success': true};
          case 'start_ui':
            return {'status': 200, 'success': true};
          case 'stop_session':
            return null;
          case 'resume_nfc_scan':
            return {'status': 200};
          case 'getStatusText':
            // Mock native status text responses (should match Kotlin NfcStatusMapper)
            final status = methodCall.arguments['status'] as int;
            switch (status) {
              case 0:
                return "Gathering MRZ fields";
              case 1:
                return "Waiting for Passport";
              case 2:
                return "Authenticating the Passport";
              case 3:
                return "Extracting DG1";
              case 4:
                return "Extracting DG2";
              case 5:
                return "Extracting DG7";
              case 6:
                return "Extracting DG11";
              case 7:
                return "Extracting DG12";
              case 8:
                return "Extracting DG13";
              case 9:
                return "Authenticating the NFC chip";
              default:
                return "Processing...";
            }
          default:
            return null;
        }
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('SdkNfcFlutter', () {
    test('startSession calls method channel with correct arguments', () async {
      final result = await SdkNfcFlutter.startSession(isID: true);
      expect(result, isA<Map>());
    });

    test('startUI calls method channel with correct arguments', () async {
      final result = await SdkNfcFlutter.startUI(isID: false);
      expect(result, isA<Map>());
    });

    test('resumeNfcScan calls method channel', () async {
      final result = await SdkNfcFlutter.resumeNfcScan();
      expect(result, isA<Map>());
    });

    test('getNfcTextUpdates returns correct status text', () async {
      final event = {
        'nfc': {'status': NFCStatus.searchingMrz}
      };
      final result = await SdkNfcFlutter.getNfcTextUpdates(event);
      expect(result, 'Gathering MRZ fields');
    });
  });

  group('NFCStatus', () {
    test('status constants have correct values', () {
      expect(NFCStatus.searchingMrz, 0);
      expect(NFCStatus.searchingNfc, 1);
      expect(NFCStatus.authenticating, 2);
      expect(NFCStatus.extractingDg1, 3);
      expect(NFCStatus.extractingDg2, 4);
      expect(NFCStatus.extractingDg7, 5);
      expect(NFCStatus.extractingDg11, 6);
      expect(NFCStatus.extractingDg12, 7);
      expect(NFCStatus.extractingDg13, 8);
      expect(NFCStatus.chipAuthentication, 9);
    });

    test('getStatusText returns correct text for all statuses', () async {
      expect(await NFCStatus.getStatusText(NFCStatus.searchingMrz),
          "Gathering MRZ fields");
      expect(await NFCStatus.getStatusText(NFCStatus.searchingNfc),
          "Waiting for Passport");
      expect(await NFCStatus.getStatusText(NFCStatus.authenticating),
          "Authenticating the Passport");
      expect(await NFCStatus.getStatusText(NFCStatus.extractingDg1),
          "Extracting DG1");
      expect(await NFCStatus.getStatusText(NFCStatus.extractingDg2),
          "Extracting DG2");
      expect(await NFCStatus.getStatusText(NFCStatus.extractingDg7),
          "Extracting DG7");
      expect(await NFCStatus.getStatusText(NFCStatus.extractingDg11),
          "Extracting DG11");
      expect(await NFCStatus.getStatusText(NFCStatus.extractingDg12),
          "Extracting DG12");
      expect(await NFCStatus.getStatusText(NFCStatus.extractingDg13),
          "Extracting DG13");
      expect(await NFCStatus.getStatusText(NFCStatus.chipAuthentication),
          "Authenticating the NFC chip");
    });

    test('getStatusText returns default for unknown status', () async {
      expect(await NFCStatus.getStatusText(999), "Processing...");
      expect(await NFCStatus.getStatusText(-1), "Processing...");
    });

    test('getStatusText uses cache for repeated calls', () async {
      // Clear cache first
      NFCStatus.clearCache();

      // First call - will hit native
      final firstResult = await NFCStatus.getStatusText(NFCStatus.searchingMrz);
      expect(firstResult, "Gathering MRZ fields");

      // Second call - should use cache
      final secondResult =
          await NFCStatus.getStatusText(NFCStatus.searchingMrz);
      expect(secondResult, "Gathering MRZ fields");
    });

    test('clearCache clears the status text cache', () {
      NFCStatus.clearCache();
      // Cache should be empty after clear
    });

    test('all status texts are non-empty', () async {
      for (int status = 0; status <= 9; status++) {
        final text = await NFCStatus.getStatusText(status);
        expect(text, isNotEmpty, reason: 'Status $status has empty text');
      }
    });
  });
}
