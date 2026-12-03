// ignore_for_file: use_key_in_widget_constructors

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sdk_core_flutter/sdk_core_flutter.dart';
import 'package:sdk_sdc_flutter/sdk_sdc_flutter.dart';
import 'package:sdk_sdc_flutter_example/constants.dart';
import 'package:sdk_sdc_flutter_example/poa_page.dart';
import './sdc_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Au10tix Flutter SDC Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: HomePage(),
      routes: {
        SDCPage.routeName: (ctx) => SDCPage(),
        POAPage.routeName: (ctx) => POAPage(),
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const String _authToken = workflowResponse;
  var sdcUIResult;
  bool _localClassificationEnabled = false;
  bool _modelsDownloaded = false;
  int _filesState = 0; // 0 = notDownloaded, 1 = downloading, 2 = downloaded, 3 = error
  Map<String, int> _modelsAvailability = {};

  @override
  void initState() {
    super.initState();
    _checkModelsStatus();
  }

  Future<void> _checkModelsStatus() async {
    try {
      final downloaded = await SdkSdcFlutter.areModelsDownloaded();
      final state = await SdkSdcFlutter.modelsActionState();
      final availability = await SdkSdcFlutter.modelsAvailabilityStatus();
      setState(() {
        _modelsDownloaded = downloaded;
        _filesState = state;
        _modelsAvailability = availability;
      });
    } catch (error) {
      if (kDebugMode) {
        print('Error checking models status: $error');
      }
    }
  }

  void _showToast(String message, Color bgColor) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: bgColor,
      ),
    );
  }
  bool suspiciousBehavior = false;

  Future<void> _prepareSDK(BuildContext context) async {
    try {
      final result = await Au10tix.init(_authToken);
      if (result.containsKey("init")) {
        _showToast(result["init"].toString(), Colors.green);
      }
    } on PlatformException catch (error) {
      _showToast(error.message!, Colors.red);
      // ignore: empty_catches
    } catch (error) {}
  }

  Future<void> _sendWorkflowRequest(BuildContext context) async {
    try {
      final result = await Au10tix.sendWorkflowRequest();
      if (result.containsKey("beKit")) {
        _showToast(result["beKit"]["message"].toString(), Colors.green);
      }
    } on PlatformException catch (error) {
      _showToast(error.message!, Colors.red);
      // ignore: empty_catches
    } catch (error) {}
  }

  Future<void> _sendFEC(BuildContext context) async {
    try {
      final result =
          await SdkSdcFlutter.performFEC(sdcUIResult['sdc']['croppedFilePath']);
      if (result.containsKey("fec")) {
        if (kDebugMode) {
          print(result["fec"].toString());
        }
        _showToast(
            'FEC Result = ${result["fec"]["classificationResult"].toString()}',
            Colors.green);
      }
    } on PlatformException catch (error) {
      _showToast(error.message!, Colors.red);
      // ignore: empty_catches
    } catch (error) {}
  }

  Future<void> _startSDCUI({bool isFrontSide = true, bool suspiciousBehavior = false}) async {
    try {
      //UI config is optional
      UIConfig uiConfig = UIConfig(
          showIntroScreen: true,
          showCloseButton: true,
          showPrimaryButton: true,
          canUpload: true);
      
      // Create suspicious behavior config if enabled
      SuspiciousBehaviorConfig? suspiciousBehaviorConfig;
      if (suspiciousBehavior) {
        suspiciousBehaviorConfig = const SuspiciousBehaviorConfig();
      }
      
      sdcUIResult = await SdkSdcFlutter.startSDCUI(
          uiConfig: uiConfig,
          isFrontSide: isFrontSide,
          localClassification: _localClassificationEnabled,
          suspiciousBehaviorConfig: suspiciousBehaviorConfig);
      if (kDebugMode) {
        print(sdcUIResult.toString());
      }
    } on PlatformException catch (error) {
      if (kDebugMode) {
        print(error.message);
      }
    }
  }

  Future<void> _startPOAUI() async {
    try {
      //UI config is optional
      UIConfig uiConfig = UIConfig(
          showIntroScreen: true,
          showCloseButton: true,
          showPrimaryButton: true,
          canUpload: true);
      final result = await SdkSdcFlutter.startPOAUI(uiConfig: uiConfig);
      if (kDebugMode) {
        print(result.toString());
      }
    } on PlatformException catch (error) {
      if (kDebugMode) {
        print(error.message);
      }
    }
  }

  Future<void> _downloadModels(BuildContext context) async {
    setState(() {
      _filesState = 1; // downloading
    });
    try {
      await SdkSdcFlutter.downloadModels();
      await _checkModelsStatus();
      _showToast('Models downloaded successfully', Colors.green);
    } on PlatformException catch (error) {
      await _checkModelsStatus(); // Get actual state from SDK
      _showToast(error.message ?? 'Download failed', Colors.red);
    } catch (error) {
      await _checkModelsStatus(); // Get actual state from SDK
      _showToast('Download failed', Colors.red);
    }
  }

  Future<void> _deleteModels(BuildContext context) async {
    try {
      await SdkSdcFlutter.deleteModels();
      await _checkModelsStatus();
      _showToast('Models deleted successfully', Colors.green);
    } on PlatformException catch (error) {
      _showToast(error.message ?? 'Delete failed', Colors.red);
    } catch (error) {
      _showToast('Delete failed', Colors.red);
    }
  }

  Future<void> _warmupManager(BuildContext context) async {
    try {
      await SdkSdcFlutter.warmupClassificationManager();
      _showToast('Manager warmed up successfully', Colors.green);
    } on PlatformException catch (error) {
      _showToast(error.message ?? 'Warmup failed', Colors.red);
    } catch (error) {
      _showToast('Warmup failed', Colors.red);
    }
  }

  String _getFilesStateText() {
    // filesState values:
    // 0 = available
    // 1 = downloading
    // 2 = deleting
    // 3 = warmingUp
    // 4 = updating
    
    // Use _modelsDownloaded for actual download status
    if (_filesState == 1) {
      return 'Downloading...';
    } else if (_filesState == 2) {
      return 'Deleting...';
    } else if (_filesState == 3) {
      return 'Warming Up...';
    } else if (_filesState == 4) {
      return 'Updating...';
    } else {
      // filesState = 0 (available)
      return _modelsDownloaded ? 'Downloaded' : 'Not Downloaded';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plugin sdc example app'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () => _prepareSDK(context),
                child: const Text("Prepare SDK"),
              ),
              const SizedBox(height: 20),
              // Local Classification Section
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blue),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Local Classification',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SwitchListTile(
                      title: const Text('Enable Local SDC'),
                      value: _localClassificationEnabled,
                      onChanged: (bool value) {
                        setState(() {
                          _localClassificationEnabled = value;
                        });
                      },
                    ),
                    Text('Models Status: ${_getFilesStateText()}'),
                    const SizedBox(height: 10),
                    // Display individual model availability
                    if (_modelsAvailability.isNotEmpty) ...[
                      ..._modelsAvailability.entries.map((entry) {
                        final modelName = entry.key;
                        final status = entry.value == 0 ? '✅ Downloaded' : '❌ Missing';
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            '$modelName: $status',
                            style: TextStyle(
                              fontSize: 12,
                              color: entry.value == 0 ? Colors.green : Colors.red,
                            ),
                          ),
                        );
                      }).toList(),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: _filesState == 1
                              ? null
                              : () => _downloadModels(context),
                          child: const Text('Download Models'),
                        ),
                        ElevatedButton(
                          onPressed:
                              _modelsDownloaded ? () => _deleteModels(context) : null,
                          child: const Text('Delete Models'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed:
                          _modelsDownloaded ? () => _warmupManager(context) : null,
                      child: const Text('Warmup Manager'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pushNamed(
                    SDCPage.routeName,
                    arguments: {
                      "isFrontSide": true,
                      "localClassification": _localClassificationEnabled
                    }),
                child: const Text("Start SDC - Front"),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pushNamed(
                    SDCPage.routeName,
                    arguments: {
                      "isFrontSide": false,
                      "localClassification": _localClassificationEnabled
                    }),
                child: const Text("Start SDC - Back"),
              ),
              ElevatedButton(
                onPressed: () => _startSDCUI(),
                child: const Text("Start SDC UI - Front"),
              ),
              ElevatedButton(
                onPressed: () => _startSDCUI(isFrontSide: false),
                child: const Text("Start SDC UI - Back"),
              ),
              ElevatedButton(
                onPressed: () =>
                    Navigator.of(context).pushNamed(POAPage.routeName),
                child: const Text("Start POA"),
              ),
              ElevatedButton(
                onPressed: () => _startPOAUI(),
                child: const Text("Start POA UI"),
              ),
              ElevatedButton(
                onPressed: () => _sendWorkflowRequest(context),
                child: const Text("Send Workflow Request"),
              ),
              ElevatedButton(
                onPressed: () => _sendFEC(context),
                child: const Text("Send FEC Request"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
