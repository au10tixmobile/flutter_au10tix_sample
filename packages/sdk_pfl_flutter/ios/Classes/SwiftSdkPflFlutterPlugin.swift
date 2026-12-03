import Flutter
import UIKit
import sdk_core_flutter
import Au10tixCore
import Au10tixBaseUI
import Au10tixPassiveFaceLivenessKit
import Au10tixPassiveFaceLivenessUI

public class SwiftSdkPflFlutterPlugin: SdkBasePlugin, FlutterPlugin, PFLSessionDelegate {
    
    static var channelName = "sdk_pfl_flutter"
    static var eventChannel = "sdk_pfl_flutter/stream"
    static var viewType = "au10tixCameraViewPFL"
    private static var featureName = "pfl"
    private var isManualCapture = false
    private var image: Data?
    private var isUI = false
    private lazy var session: PFLSession = {
        let pflSession = PFLSession()
        return pflSession
    }()
    
    //MARK: - Flutter plugin
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        SwiftSdkPflFlutterPlugin(registrar: registrar)
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        self.result = result
        let args = call.arguments as? [String: Any?] ?? [:]
        let suspiciousBehaviorConfig = args["suspiciousBehaviorConfig"] as? [String: Any]
        
        if call.method == "start_session" {
            self.session.delegate = self
            if (args["isF2F"] as? Bool? ?? false) ?? false {
                self.session.resultShouldBeDesignatedTo(flow: .faceComparision)
            }
            if let microphoneEnabled = args["enableMicrophone"] as? Bool{
                self.session.isMicrophoneEnabled = microphoneEnabled ?? true
            }
            
            // Configure suspicious behavior detection if provided
            if let configDict = suspiciousBehaviorConfig {
                let suspiciousConfig = createSuspiciousBehaviorConfig(from: configDict)
                self.session.suspiciousBehaviorConfig = suspiciousConfig
            }
            
            startSession(for: session)
            isManualCapture = false
        }
        else if call.method == "start_ui" {
            isUI = true
            
            // Apply suspicious behavior config to args if provided
            var updatedArgs = args
            if let configDict = suspiciousBehaviorConfig {
                updatedArgs["suspiciousBehaviorConfig"] = configDict
            }
            
            startUI(with: updatedArgs)
        }
        else if call.method == "stop_session"{
            print("stopSession")
            self.session.stop()
        }
        else if call.method == "capture" {
            self.session.captureImage(.cameraCapture)
            isManualCapture = true
        }
        else if call.method == "validate" {
            guard let image = self.image else {
                //todo: send error
                return
            }
            self.session.validateImage(image)
        }
    }
    
    public override func getFeatureViewController(configs: UIComponentConfigs, args: [String : Any?], navigationDelegate: UIComponentViewControllerNavigationDelegate?) -> UIComponentBaseViewController? {
        let vc = PFLViewController(configs: configs, navigationDelegate: navigationDelegate)
        vc.pflDelegate = self
        if (args["isF2F"] as? Bool? ?? false) ?? false {
            vc.validationFlow = .faceComparision
        }
        if let microphoneEnabled = args["enableMicrophone"] as? Bool {
            vc.isMicrophoneEnabled = microphoneEnabled
        }
        
        // Configure suspicious behavior detection if provided
        if let configDict = args["suspiciousBehaviorConfig"] as? [String: Any] {
            let suspiciousConfig = createSuspiciousBehaviorConfig(from: configDict)
            vc.suspiciousBehaviorConfig = suspiciousConfig
        }
        
        return vc
    }
    
    public override func getFeatureName() -> String {
        return SwiftSdkPflFlutterPlugin.featureName
    }
    
    //MARK: - Lifecycle
    
    init(registrar: FlutterPluginRegistrar){
        super.init()
        initChannel(with: self, registrar: registrar, channelName: SwiftSdkPflFlutterPlugin.channelName, cameraViewType: SwiftSdkPflFlutterPlugin.viewType,
                    eventChannelName: SwiftSdkPflFlutterPlugin.eventChannel)
    }
    
    deinit{
        self.session.stop()
        self.session.delegate = nil
    }
    
    //MARK: - PFL Delegates
    
    public func  pflSession(_ pflSession: PFLSession, didCapture image: Data, qualityFeedback: QualityFaultOptions, faceBoundingBox: CGRect?, helmetResult: HelmetResult?, suspiciousBehaviorDetected: SuspiciousBehaviorDetection?) {
        self.session.pauseCamera()
        let isSuspicious = suspiciousBehaviorDetected?.suspiciousBehavior ?? false
        self.image = image
        let filePath = FileUtils.saveToFile(data: image)
        sendResult(msg: [SwiftSdkPflFlutterPlugin.featureName : ["status": qualityFeedback.contains(.noFault) ? 1 : 0, "imagePath": filePath, "suspiciousBehaviorDetected": isSuspicious]])
    }
    
    public func pflSession(_ pflSession: PFLSession, didRecieve qualityFeedback: QualityFaultOptions) {
        streamHandler.onUpdate(update: [SwiftSdkPflFlutterPlugin.featureName : ["status": getStatusCode(from: qualityFeedback)]])
    }
    
    public func pflSession(_ pflSession: PFLSession, didConcludeWith result: PFLResponse, for image: Data) {
        if result.probability != nil {
            if result.probability ?? -1 > 0.51{
                handleResult(status: 1, details: "Liveness Passed", result:  result)
            } else {
                handleResult(status: 0, details: "Liveness Failed", result:  result)
            }
        }
        else if result.error != nil {
            handleResult(status: 0, details: "\(result.error ?? "Image could not be analyzed for liveness")", result:  result)
        }
        else if let errorMessage = result.message {
            handleResult(status: 0, details: errorMessage, result:  result)
        }
    }
    
    private func handleResult(status: Int, details: String, result: PFLResponse){
        super.sendResult(msg: [SwiftSdkPflFlutterPlugin.featureName: ["status": status, "details": details,
                                                                      "result": ["probability": result.probability,
                                                                                 "quality": result.quality, "score": result.score]]])
    }
    
    public func pflSession(_ pflSession: PFLSession, didPassProbabilityThresholdFor image: Data) {
        self.session.stop()
    }
    
    public func pflSession(_ pflSession: PFLSession, didFailWith error: PFLSessionError) {
        sendErrorResult(msg: error.localizedDescription, code: "PFLSessionError", details: nil)
        //
    }
    
    public func pflSession(_ pflSession: PFLSession, didStartValidating image: Data) {
        //no-op
    }
    
    //MARK: - Helper Methods
    
    /**The method below aligns the iOS codes with the android codes**/
    internal func getStatusCode(from qualityFeedback: QualityFaultOptions) -> Int{
        guard qualityFeedback.count > 0 else { return 200 }
        if qualityFeedback.contains(.deviceNotVerticle) {
            return 301
        }
        
        if qualityFeedback.contains(.unstable) {
            return 306
        }
        
        let checkObjectsFaults: Set<QualityFault> = [.faceNotDetectedInImage, .faceNotFacingDirectlyAtCamera, .tooManyFaces]
        if qualityFeedback.intersection(checkObjectsFaults).count > 0 {
            if qualityFeedback.contains(.tooManyFaces) { return 303 }
            if qualityFeedback.contains(.faceNotFacingDirectlyAtCamera) { return 302 }
            if qualityFeedback.contains(.faceNotDetectedInImage) { return 302 }
        }
        
        let indicationFaults: Set<QualityFault> = [.faceTooFarFromCamera, .faceTooCloseToCamera, .moveDown, .moveLeft, .moveUp, .moveRight]
        if qualityFeedback.intersection(indicationFaults).count > 0 {
            if qualityFeedback.contains(.faceTooFarFromCamera) { return 304 }
            if qualityFeedback.contains(.faceTooCloseToCamera) {
                return 305
            }
            if qualityFeedback.contains(.moveDown) { return 312 }
            if qualityFeedback.contains(.moveUp) { return 313 }
            if qualityFeedback.contains(.moveLeft) { return 310 }
            if qualityFeedback.contains(.moveRight) { return 311 }
        }
        
        return 200
    }
    
    // MARK: - Suspicious Behavior Config Helper
    
    private func createSuspiciousBehaviorConfig(from dict: [String: Any]) -> SuspiciousBehaviorConfig {
        return SuspiciousBehaviorConfig(
            similarityThreshold: dict["similarityThreshold"] as? Float ?? 0.003,
            stillDeviceThreshold: dict["stillDeviceThreshold"] as? Double ?? 0.01,
            rectangleDriftDelta: CGFloat(dict["rectangleDriftDelta"] as? Double ?? 0.01),
            minimumConfidence: dict["minimumConfidence"] as? Float ?? 0.1,
            minimumAspectRatio: dict["minimumAspectRatio"] as? Float ?? 0.3,
            checkInterval: dict["checkInterval"] as? Int ?? 5,
            riskThreshold: dict["riskThreshold"] as? Float ?? 45.0,
            visualSimilarityWeight: dict["visualSimilarityWeight"] as? Float ?? 35.0,
            motionAnomaliesWeight: dict["motionAnomaliesWeight"] as? Float ?? 30.0,
            spatialConsistencyWeight: dict["spatialConsistencyWeight"] as? Float ?? 20.0,
            temporalPatternsWeight: dict["temporalPatternsWeight"] as? Float ?? 15.0,
            treatMissingSensorsAsSuspicious: dict["treatMissingSensorsAsSuspicious"] as? Bool ?? true,
            missingSensorRiskScore: dict["missingSensorRiskScore"] as? Float ?? 25.0,
            enableSpatialAnalysis: dict["enableSpatialAnalysis"] as? Bool ?? true,
            spatialSuspicionThreshold: dict["spatialSuspicionThreshold"] as? Float ?? 0.5,
            spatialGridSize: dict["spatialGridSize"] as? Int ?? 4,
            temporalWindowSize: dict["temporalWindowSize"] as? Int ?? 30,
            timingVarianceThreshold: dict["timingVarianceThreshold"] as? Double ?? 0.001,
            enableDebugLogging: dict["enableDebugLogging"] as? Bool ?? false
        )
    }
}
