// ignore_for_file: use_key_in_widget_constructors

import 'dart:io' show File;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sdk_core_flutter/camera_view.dart';
import 'package:sdk_nfc_flutter/sdk_nfc_flutter.dart';

class NFCPage extends StatefulWidget {
  static const routeName = '/nfc-page';

  @override
  State<NFCPage> createState() => _NFCPageState();
}

class _NFCPageState extends State<NFCPage> {
  Map? _hasResult;
  bool _isID = false;
  int _currentNfcStatus = 0;
  String? _errorMessage;
  bool _hasError = false;

  // Local NFC status constants
  static const int statusSearchingMrz = 0;
  static const int statusSearchingNfc = 1;
  static const int statusAuthenticating = 2;
  static const int statusExtractingDg1 = 3;
  static const int statusExtractingDg2 = 4;
  static const int statusExtractingDg7 = 5;
  static const int statusExtractingDg11 = 6;
  static const int statusExtractingDg12 = 7;
  static const int statusExtractingDg13 = 8;
  static const int statusChipAuthentication = 9;

  void _onRefreshClicked() {
    setState(() {
      _hasResult = null;
      _currentNfcStatus = 0;
      _errorMessage = null;
      _hasError = false;
    });
    _startNFC();
  }

  void _onApproveClicked() {
    Navigator.of(context).pop(_hasResult);
  }

  Future<void> _startNFC() async {
    try {
      if (kDebugMode) {
        print('=== STARTING NFC SESSION ===');
        print('isID: $_isID');
      }

      final result = await SdkNfcFlutter.startSession(
        isID: _isID,
      );

      if (kDebugMode) {
        print('=== NFC SESSION RESULT ===');
        print('Result: $result');
        print('Result type: ${result.runtimeType}');
      }

      if (mounted) {
        // Check if result contains error from plugin level
        final data = result['nfc'] ?? result['passport'] ?? result;
        final hasError = data['error'] == true || data['errorMessage'] != null;

        setState(() {
          _hasResult = result;
          _hasError = hasError;
          _errorMessage =
              hasError ? (data['errorMessage'] ?? 'Scan failed') : null;
        });
      }
    } catch (error) {
      if (kDebugMode) {
        print('=== UNEXPECTED ERROR ===');
        print('Error: $error');
      }

      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'Unexpected error';
          _hasResult = null;
          _currentNfcStatus = 0;
        });
      }
    }
  }

  Future<String> _getNFCStatusText(dynamic update,
      [bool isResult = false]) async {
    if (update != null) {
      final data = update['nfc'] ?? update['passport'] ?? update;
      if (data['error'] == true || data['errorMessage'] != null) {
        return data['errorMessage'] ?? 'Error occurred';
      }
    }

    if (_hasError && _errorMessage != null) {
      return 'Error occurred';
    }
    if (isResult && _hasResult != null) {
      return 'Scan completed';
    }
    if (update == null) return 'Ready to scan';
    return await _getNfcTextUpdates(update);
  }

  Future<String> _getNfcTextUpdates(dynamic event,
      [bool isFinal = false]) async {
    if (event == null) return 'Processing...';

    if (kDebugMode) {
      print('_getNfcTextUpdates called with event: $event, isFinal: $isFinal');
      print('Event keys: ${event?.keys?.toList()}');
      print('Event nfc data: ${event['nfc']}');
      print('Event passport data: ${event['passport']}');
    }

    // Check for progress message from Swift datasource first
    final progressMessage = event['nfc']?['progress'] ?? event['passport']?['progress'];
    if (progressMessage != null && progressMessage is String && progressMessage.isNotEmpty) {
      if (kDebugMode) {
        print('Using progress message from datasource: $progressMessage');
      }
      return progressMessage;
    }

    final status = event['nfc']?['status'] ?? event['passport']?['status'] ?? 0;

    if (kDebugMode) {
      print(
          'Status extracted from event: $status (type: ${status.runtimeType})');
    }

    if (isFinal && status == statusSearchingNfc) {
      return 'NFC Completed';
    }

    final statusText = await NFCStatus.getStatusText(status);

    if (kDebugMode) {
      print('Status text resolved to: $statusText');
    }

    return statusText;
  }

  @override
  Widget build(BuildContext context) {
    final arguments = (ModalRoute.of(context)?.settings.arguments ??
        <String, dynamic>{}) as Map;

    _isID = arguments['isID'] ?? true;

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: _onBackPressed),
        title: Text(_isID ? 'NFC ID Page' : 'NFC Passport Page'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                _hasResult == null &&
                        _currentNfcStatus < statusAuthenticating &&
                        !_hasError
                    ? Au10tixCameraView(
                        featureHandlerFn: _startNFC,
                        viewType: "Au10tixNFCCameraView",
                      )
                  : _hasResult != null &&
                          (_hasResult!['nfc']?['imagePath'] != null ||
                              _hasResult!['passport']?['imagePath'] != null)
                      ? Image.file(
                          File(_hasResult!['nfc']?['imagePath'] ??
                              _hasResult!['passport']?['imagePath']),
                          width: MediaQuery.of(context).size.width,
                          height: MediaQuery.of(context).size.width / (3 / 4),
                          fit: BoxFit.fitHeight,
                        )
                      : Container(
                          width: MediaQuery.of(context).size.width,
                          height: MediaQuery.of(context).size.width / (3 / 4),
                          color: _hasError ? Colors.red[100] : Colors.grey[300],
                          child: Center(
                            child: Icon(
                              _hasError
                                  ? Icons.error_outline
                                  : _currentNfcStatus == statusAuthenticating
                                      ? Icons.security
                                      : Icons.nfc,
                              size: 64,
                              color: _hasError
                                  ? Colors.red
                                  : _currentNfcStatus == statusAuthenticating
                                      ? Colors.amber
                                      : Colors.grey,
                            ),
                          ),
                        ),
              Positioned.fill(
                child: Align(
                  alignment: Alignment.center,
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.8,
                    height: (MediaQuery.of(context).size.width * 0.8) * 0.63,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _hasError
                            ? Colors.red
                            : _hasResult == null
                                ? (_currentNfcStatus == statusAuthenticating
                                    ? Colors.amber
                                    : Colors.white)
                                : ((_hasResult!['nfc']?['status'] ?? 
                                       _hasResult!['passport']?['status']) == 1
                                    ? Colors.green
                                    : Colors.red),
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Icon(
                        _isID ? Icons.credit_card : Icons.menu_book,
                        size: 48,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                  ),
                ),
              ),
              _hasResult == null && !_hasError
                  ? StreamBuilder<dynamic>(
                      stream: SdkNfcFlutter.streamNfcUpdates(),
                      builder: (context, snapshot) {
                        if (kDebugMode) {
                          print(
                              'Stream snapshot: hasData=${snapshot.hasData}, data=${snapshot.data}');
                          if (snapshot.hasError) {
                            print('Stream error: ${snapshot.error}');
                          }
                          if (snapshot.connectionState !=
                              ConnectionState.none) {
                            print(
                                'Stream connection state: ${snapshot.connectionState}');
                          }
                        }

                        if (snapshot.hasError) {
                          return StatusLabel('Error: ${snapshot.error}',
                              isError: true);
                        }

                        if (snapshot.hasData && snapshot.data != null) {
                          try {
                            final data = snapshot.data?['nfc'] ??
                                snapshot.data?['passport'] ??
                                snapshot.data;
                            if (data != null &&
                                (data['error'] == true ||
                                    data['errorMessage'] != null)) {
                              final errorMsg =
                                  data['errorMessage'] ?? 'NFC scan failed';

                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted && !_hasError) {
                                  setState(() {
                                    _hasError = true;
                                    _errorMessage = errorMsg;
                                    _hasResult = snapshot.data;
                                  });
                                }
                              });

                              return StatusLabel(errorMsg, isError: true);
                            }

                            final currentStatus = snapshot.data?['nfc']
                                    ?['status'] ??
                                snapshot.data?['passport']?['status'] ??
                                0;

                            if (currentStatus != _currentNfcStatus) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) {
                                  setState(() {
                                    _currentNfcStatus = currentStatus;
                                  });
                                }
                              });
                            }

                            return FutureBuilder<String>(
                              future: _getNfcTextUpdates(snapshot.data ?? {}),
                              builder: (context, textSnapshot) {
                                if (textSnapshot.hasData) {
                                  final statusText = textSnapshot.data!;
                                  if (kDebugMode) {
                                    print(
                                        'Status text from update: $statusText');
                                    print(
                                        'Current NFC status: $_currentNfcStatus');
                                    if (_currentNfcStatus ==
                                        statusAuthenticating) {
                                      print(
                                          'HIDING CAMERA VIEW - Authentication in progress');
                                    }
                                  }
                                  return StatusLabel(statusText);
                                } else {
                                  return StatusLabel('Processing...');
                                }
                              },
                            );
                          } catch (e) {
                            if (kDebugMode) {
                              print('Error processing stream data: $e');
                            }
                            return StatusLabel('Processing...');
                          }
                        } else {
                          return StatusLabel('Ready to scan');
                        }
                      })
                  : _hasError
                      ? StatusLabel(_errorMessage ?? 'Error occurred',
                          isError: true)
                      : FutureBuilder<String>(
                          future: _getNFCStatusText(null, true),
                          builder: (context, snapshot) {
                            return StatusLabel(
                                snapshot.data ?? 'Scan completed');
                          },
                        ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FloatingActionButton(
                    onPressed: _hasResult == null && !_hasError
                        ? null
                        : _hasError ||
                                (_hasResult != null &&
                                    (_hasResult!['nfc']?['status'] ?? 
                                     _hasResult!['passport']?['status']) != 1)
                            ? _onRefreshClicked
                            : _onApproveClicked,
                    heroTag: "main",
                    backgroundColor: _hasError
                        ? Colors.red
                        : _hasResult == null
                            ? Colors.grey
                            : (_hasResult!['nfc']?['status'] ?? 
                               _hasResult!['passport']?['status']) == 1
                                ? Colors.green
                                : Colors.orange,
                    child: Icon(
                      _hasError
                          ? Icons.refresh
                          : _hasResult == null
                              ? Icons.nfc
                              : (_hasResult!['nfc']?['status'] ?? 
                                 _hasResult!['passport']?['status']) == 1
                                  ? Icons.check
                                  : Icons.refresh,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(_hasError
                      ? 'Retry'
                      : _hasResult == null
                          ? 'Scanning...'
                          : (_hasResult!['nfc']?['status'] ?? 
                             _hasResult!['passport']?['status']) == 1
                              ? 'Approve'
                              : 'Retry'),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    try {
      SdkNfcFlutter.stopSession();
    } catch (e) {
      if (kDebugMode) {
        print('Error stopping session on dispose: $e');
      }
    }
    super.dispose();
  }

  void _onBackPressed() {
    try {
      SdkNfcFlutter.stopSession();
    } catch (e) {
      if (kDebugMode) {
        print('Error stopping session: $e');
      }
    }
    Navigator.of(context).pop();
  }
}

class StatusLabel extends StatelessWidget {
  final String data;
  final bool isError;

  const StatusLabel(this.data, {this.isError = false});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            color: isError ? Colors.red[800] : Colors.grey[800],
            padding: const EdgeInsets.all(5),
            child: Text(
              data,
              style: const TextStyle(
                fontSize: 20,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
