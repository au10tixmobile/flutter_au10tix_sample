class SuspiciousBehaviorConfig {
  /// The number of frames to collect before performing a suspicious behavior check.
  /// Analyzes ALL frames in the interval for comprehensive detection.
  final int checkInterval;

  /// The maximum acceptable device motion (gyroscope rotation rate) to consider the device as still.
  /// If the absolute rotation rate on any axis exceeds this threshold, the device is considered moving.
  final double stillDeviceThreshold;

  // Android-specific properties
  /// Android: The maximum change in detected rectangle position between frames allowed
  /// before it is considered as "drifting". Higher values allow more drift tolerance.
  final double preFilterThreshold;

  /// Android: The maximum allowable distance between two image feature prints
  /// to consider them as similar. Lower values indicate stricter comparison.
  final double fastFilterThreshold;

  /// Android: Specifies a minimum confidence score of the rectangle(s) to look for, range [0.0, 1.0].
  /// Any rectangles with a lower confidence score will not be returned.
  final double pixelPerfectThreshold;

  // iOS legacy properties
  /// iOS: The maximum change in detected rectangle position between frames allowed
  /// before it is considered as "drifting". Higher values allow more drift tolerance.
  final double rectangleDriftDelta;

  /// iOS: The maximum allowable distance between two image feature prints
  /// to consider them as similar. Lower values indicate stricter comparison.
  /// Default updated to 0.003 (was 0.009) for stricter security.
  final double similarityThreshold;

  /// iOS: Specifies a minimum confidence score of the rectangle(s) to look for, range [0.0, 1.0].
  /// Any rectangles with a lower confidence score will not be returned.
  final double minimumConfidence;

  /// iOS: Specifies the minimum aspect ratio of the rectangle(s) to look for, range [0.0, 1.0]
  final double minimumAspectRatio;

  // iOS Risk Scoring (new in 4.7.0)

  /// iOS: Overall risk threshold for determining suspicious behavior (0–100 scale).
  /// Lower values are more sensitive; higher values are more tolerant.
  final double riskThreshold;

  /// iOS: Weight for the visual similarity component (0–40 points max).
  final double visualSimilarityWeight;

  /// iOS: Weight for the motion anomalies component (0–30 points max).
  final double motionAnomaliesWeight;

  /// iOS: Weight for the spatial consistency component (0–20 points max).
  final double spatialConsistencyWeight;

  /// iOS: Weight for the temporal patterns component (0–15 points max).
  final double temporalPatternsWeight;

  // iOS Advanced Features (new in 4.7.0)

  /// iOS: Treat missing/unavailable sensors (gyro) as suspicious.
  /// Recommended `true` to detect emulators and virtual cameras.
  final bool treatMissingSensorsAsSuspicious;

  /// iOS: Risk score assigned when sensors are missing/unavailable (0–30 points).
  final double missingSensorRiskScore;

  // iOS Spatial Analysis (new in 4.7.0)

  /// iOS: Enable spatial pattern analysis (4×4 grid detection).
  final bool enableSpatialAnalysis;

  /// iOS: Suspicion threshold for spatial patterns (0.0–1.0).
  /// Higher values = more tolerant (fewer false positives).
  final double spatialSuspicionThreshold;

  /// iOS: Grid size for spatial analysis (NxN regions). Default 4 (4×4 = 16 regions).
  final int spatialGridSize;

  // iOS Temporal Fingerprint (new in 4.7.0)

  /// iOS: Number of frames to keep in temporal fingerprint window (~1 second at 30 fps).
  final int temporalWindowSize;

  /// iOS: Threshold for frame timing variance (seconds).
  /// Values below this are considered unnaturally regular (screen recording detection).
  final double timingVarianceThreshold;

  // iOS Debug (new in 4.7.0)

  /// iOS: Enable verbose debug logging for troubleshooting detection issues.
  final bool enableDebugLogging;

  const SuspiciousBehaviorConfig({
    this.checkInterval = 5,
    this.stillDeviceThreshold = 0.01,
    // Android defaults
    this.preFilterThreshold = 0.02,
    this.fastFilterThreshold = 0.9,
    this.pixelPerfectThreshold = 0.4,
    // iOS legacy defaults
    this.rectangleDriftDelta = 0.01,
    this.similarityThreshold = 0.003,
    this.minimumConfidence = 0.1,
    this.minimumAspectRatio = 0.3,
    // iOS risk scoring defaults (4.7.0)
    this.riskThreshold = 45.0,
    this.visualSimilarityWeight = 35.0,
    this.motionAnomaliesWeight = 30.0,
    this.spatialConsistencyWeight = 20.0,
    this.temporalPatternsWeight = 15.0,
    // iOS advanced features defaults (4.7.0)
    this.treatMissingSensorsAsSuspicious = true,
    this.missingSensorRiskScore = 25.0,
    // iOS spatial analysis defaults (4.7.0)
    this.enableSpatialAnalysis = true,
    this.spatialSuspicionThreshold = 0.5,
    this.spatialGridSize = 4,
    // iOS temporal fingerprint defaults (4.7.0)
    this.temporalWindowSize = 30,
    this.timingVarianceThreshold = 0.001,
    // iOS debug defaults (4.7.0)
    this.enableDebugLogging = false,
  });

  /// Creates a configuration optimized for iOS platform
  factory SuspiciousBehaviorConfig.forIOS({
    int checkInterval = 5,
    double stillDeviceThreshold = 0.01,
    double rectangleDriftDelta = 0.01,
    double similarityThreshold = 0.003,
    double minimumConfidence = 0.1,
    double minimumAspectRatio = 0.3,
    double riskThreshold = 45.0,
    double visualSimilarityWeight = 35.0,
    double motionAnomaliesWeight = 30.0,
    double spatialConsistencyWeight = 20.0,
    double temporalPatternsWeight = 15.0,
    bool treatMissingSensorsAsSuspicious = true,
    double missingSensorRiskScore = 25.0,
    bool enableSpatialAnalysis = true,
    double spatialSuspicionThreshold = 0.5,
    int spatialGridSize = 4,
    int temporalWindowSize = 30,
    double timingVarianceThreshold = 0.001,
    bool enableDebugLogging = false,
  }) {
    return SuspiciousBehaviorConfig(
      checkInterval: checkInterval,
      stillDeviceThreshold: stillDeviceThreshold,
      rectangleDriftDelta: rectangleDriftDelta,
      similarityThreshold: similarityThreshold,
      minimumConfidence: minimumConfidence,
      minimumAspectRatio: minimumAspectRatio,
      riskThreshold: riskThreshold,
      visualSimilarityWeight: visualSimilarityWeight,
      motionAnomaliesWeight: motionAnomaliesWeight,
      spatialConsistencyWeight: spatialConsistencyWeight,
      temporalPatternsWeight: temporalPatternsWeight,
      treatMissingSensorsAsSuspicious: treatMissingSensorsAsSuspicious,
      missingSensorRiskScore: missingSensorRiskScore,
      enableSpatialAnalysis: enableSpatialAnalysis,
      spatialSuspicionThreshold: spatialSuspicionThreshold,
      spatialGridSize: spatialGridSize,
      temporalWindowSize: temporalWindowSize,
      timingVarianceThreshold: timingVarianceThreshold,
      enableDebugLogging: enableDebugLogging,
      // Android defaults (not used on iOS)
      preFilterThreshold: 0.02,
      fastFilterThreshold: 0.9,
      pixelPerfectThreshold: 0.4,
    );
  }

  /// Creates a configuration optimized for Android platform
  factory SuspiciousBehaviorConfig.forAndroid({
    int checkInterval = 4,
    double stillDeviceThreshold = 0.08,
    double preFilterThreshold = 0.02,
    double fastFilterThreshold = 0.9,
    double pixelPerfectThreshold = 0.4,
  }) {
    return SuspiciousBehaviorConfig(
      checkInterval: checkInterval,
      stillDeviceThreshold: stillDeviceThreshold,
      preFilterThreshold: preFilterThreshold,
      fastFilterThreshold: fastFilterThreshold,
      pixelPerfectThreshold: pixelPerfectThreshold,
      // iOS defaults (not used on Android)
      rectangleDriftDelta: 0.01,
      similarityThreshold: 0.003,
      minimumConfidence: 0.1,
      minimumAspectRatio: 0.3,
    );
  }

  /// Converts the configuration to a map for platform channel communication
  Map<String, dynamic> toMap() {
    return {
      'checkInterval': checkInterval,
      'stillDeviceThreshold': stillDeviceThreshold,
      // Android properties
      'preFilterThreshold': preFilterThreshold,
      'fastFilterThreshold': fastFilterThreshold,
      'pixelPerfectThreshold': pixelPerfectThreshold,
      // iOS legacy properties
      'rectangleDriftDelta': rectangleDriftDelta,
      'similarityThreshold': similarityThreshold,
      'minimumConfidence': minimumConfidence,
      'minimumAspectRatio': minimumAspectRatio,
      // iOS risk scoring (4.7.0)
      'riskThreshold': riskThreshold,
      'visualSimilarityWeight': visualSimilarityWeight,
      'motionAnomaliesWeight': motionAnomaliesWeight,
      'spatialConsistencyWeight': spatialConsistencyWeight,
      'temporalPatternsWeight': temporalPatternsWeight,
      // iOS advanced features (4.7.0)
      'treatMissingSensorsAsSuspicious': treatMissingSensorsAsSuspicious,
      'missingSensorRiskScore': missingSensorRiskScore,
      // iOS spatial analysis (4.7.0)
      'enableSpatialAnalysis': enableSpatialAnalysis,
      'spatialSuspicionThreshold': spatialSuspicionThreshold,
      'spatialGridSize': spatialGridSize,
      // iOS temporal fingerprint (4.7.0)
      'temporalWindowSize': temporalWindowSize,
      'timingVarianceThreshold': timingVarianceThreshold,
      // iOS debug (4.7.0)
      'enableDebugLogging': enableDebugLogging,
    };
  }

  /// Creates a configuration from a map (for platform channel communication)
  factory SuspiciousBehaviorConfig.fromMap(Map<String, dynamic> map) {
    return SuspiciousBehaviorConfig(
      checkInterval: map['checkInterval']?.toInt() ?? 5,
      stillDeviceThreshold: map['stillDeviceThreshold']?.toDouble() ?? 0.01,
      // Android properties
      preFilterThreshold: map['preFilterThreshold']?.toDouble() ?? 0.02,
      fastFilterThreshold: map['fastFilterThreshold']?.toDouble() ?? 0.9,
      pixelPerfectThreshold: map['pixelPerfectThreshold']?.toDouble() ?? 0.4,
      // iOS legacy properties
      rectangleDriftDelta: map['rectangleDriftDelta']?.toDouble() ?? 0.01,
      similarityThreshold: map['similarityThreshold']?.toDouble() ?? 0.003,
      minimumConfidence: map['minimumConfidence']?.toDouble() ?? 0.1,
      minimumAspectRatio: map['minimumAspectRatio']?.toDouble() ?? 0.3,
      // iOS risk scoring (4.7.0)
      riskThreshold: map['riskThreshold']?.toDouble() ?? 45.0,
      visualSimilarityWeight: map['visualSimilarityWeight']?.toDouble() ?? 35.0,
      motionAnomaliesWeight: map['motionAnomaliesWeight']?.toDouble() ?? 30.0,
      spatialConsistencyWeight: map['spatialConsistencyWeight']?.toDouble() ?? 20.0,
      temporalPatternsWeight: map['temporalPatternsWeight']?.toDouble() ?? 15.0,
      // iOS advanced features (4.7.0)
      treatMissingSensorsAsSuspicious: map['treatMissingSensorsAsSuspicious'] as bool? ?? true,
      missingSensorRiskScore: map['missingSensorRiskScore']?.toDouble() ?? 25.0,
      // iOS spatial analysis (4.7.0)
      enableSpatialAnalysis: map['enableSpatialAnalysis'] as bool? ?? true,
      spatialSuspicionThreshold: map['spatialSuspicionThreshold']?.toDouble() ?? 0.5,
      spatialGridSize: map['spatialGridSize']?.toInt() ?? 4,
      // iOS temporal fingerprint (4.7.0)
      temporalWindowSize: map['temporalWindowSize']?.toInt() ?? 30,
      timingVarianceThreshold: map['timingVarianceThreshold']?.toDouble() ?? 0.001,
      // iOS debug (4.7.0)
      enableDebugLogging: map['enableDebugLogging'] as bool? ?? false,
    );
  }

  @override
  String toString() {
    return 'SuspiciousBehaviorConfig{'
        'checkInterval: $checkInterval, '
        'stillDeviceThreshold: $stillDeviceThreshold, '
        'Android(preFilterThreshold: $preFilterThreshold, '
        'fastFilterThreshold: $fastFilterThreshold, '
        'pixelPerfectThreshold: $pixelPerfectThreshold), '
        'iOS(rectangleDriftDelta: $rectangleDriftDelta, '
        'similarityThreshold: $similarityThreshold, '
        'minimumConfidence: $minimumConfidence, '
        'minimumAspectRatio: $minimumAspectRatio, '
        'riskThreshold: $riskThreshold, '
        'visualSimilarityWeight: $visualSimilarityWeight, '
        'motionAnomaliesWeight: $motionAnomaliesWeight, '
        'spatialConsistencyWeight: $spatialConsistencyWeight, '
        'temporalPatternsWeight: $temporalPatternsWeight, '
        'treatMissingSensorsAsSuspicious: $treatMissingSensorsAsSuspicious, '
        'missingSensorRiskScore: $missingSensorRiskScore, '
        'enableSpatialAnalysis: $enableSpatialAnalysis, '
        'spatialSuspicionThreshold: $spatialSuspicionThreshold, '
        'spatialGridSize: $spatialGridSize, '
        'temporalWindowSize: $temporalWindowSize, '
        'timingVarianceThreshold: $timingVarianceThreshold, '
        'enableDebugLogging: $enableDebugLogging)'
        '}';
  }
}
