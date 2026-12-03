import Flutter
import UIKit
import sdk_core_flutter
import Au10tixCore
import Au10tixBaseUI
import Au10tixSmartDocumentCaptureKit
import Au10tixSmartDocumentCaptureUI
import Au10tixProofOfAddressUI
import Au10tixSourceManager
import Au10tixLocalDataInferenceKit

public class SwiftSdkSdcFlutterPlugin: SdkBasePlugin, FlutterPlugin, SDCSessionDelegate {
    
    static var channelName = "sdk_sdc_flutter"
    static var eventChannel = "sdk_sdc_flutter/stream"
    static var viewType = "au10tixCameraViewSDC"
    private static var featureName = "sdc"
    private static var featureNamePoa = "poa"
    private var filePathForManual: Any?
    private var isUI = false
    private var isPOA = false
    private lazy var session: SDCSession = {
        let sdcSession = SDCSession()
        return sdcSession
    }()
    
    //MARK: - Flutter plugin
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        SwiftSdkSdcFlutterPlugin(registrar: registrar)
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        self.result = result
        let args = call.arguments as? [String: Any?] ?? [:]
        self.isPOA = (args["isPOA"] as? Bool? ?? false) ?? false
        let suspiciousBehaviorConfig = args["suspiciousBehaviorConfig"] as? [String: Any]
        
        if call.method == "start_session" {
            self.session.delegate = self
            if isPOA {
                self.session.flowType = .poa
            }else{
                self.session.flowType = .sdc
                self.session.isFrontSide = (args["isFrontSide"] as? Bool? ?? false) ?? false
                
                // Handle suspicious behavior config for SDC
                if let configDict = suspiciousBehaviorConfig {
                    let suspiciousConfig = createSuspiciousBehaviorConfig(from: configDict)
                    self.session.suspiciousBehaviorConfig = suspiciousConfig
                }
            }
            // Set local classification if provided
            if let localClassification = args["localClassification"] as? Bool {
                self.session.localClassification = localClassification
            }
            self.isUI = false
            startSession(for: session)
        }
        else if call.method == "start_ui" {
            isUI = true
            // Pass suspicious behavior config to UI
            var updatedArgs = args
            if let configDict = suspiciousBehaviorConfig {
                updatedArgs["suspiciousBehaviorConfig"] = configDict
            }
            startUI(with: updatedArgs)
        }
        else if call.method == "stop_session"{
            self.session.stop()
        }
        else if call.method == "capture" {
            self.session.captureImage(.cameraCapture)
        }
        else if call.method == "upload" {
            self.session.pauseCamera()
            
            let imagePath = args["imagePath"] as? String? ?? ""
            guard let imagePath = imagePath else {
                return
            }
            let imageData = FileUtils.load(fileName: imagePath)
            self.session.provide(image: imageData!, exif: ["a":"a"], orientation: CGImagePropertyOrientation.up)
            //todo: fix exif
        }
        else if call.method == "fec" {
            let imagePath = args["imagePath"] as? String? ?? ""
            guard let imagePath = imagePath else {
                return
            }
            handleFECRequest(imagePath: imagePath)
        }
        else if call.method == "delete_models" {
            Au10tixLocalDataInferenceManager.deleteModels { managerResult in
                switch managerResult {
                case .success:
                    result(["success": true])
                case .failure(let error):
                    result(FlutterError(code: "DELETE_MODELS_ERROR", message: error.localizedDescription, details: nil))
                }
            }
        }
        else if call.method == "warmup_classification_manager" {
            Au10tixLocalDataInferenceManager.warmUpClassificationManager { managerResult in
                switch managerResult {
                case .success:
                    result(["success": true])
                case .failure(let error):
                    result(FlutterError(code: "WARMUP_ERROR", message: error.localizedDescription, details: nil))
                }
            }
        }
        else if call.method == "download_models" {
            Au10tixLocalDataInferenceManager.downloadModules { managerResult in
                switch managerResult {
                case .success:
                    result(["success": true])
                case .failure(let error):
                    result(FlutterError(code: "DOWNLOAD_MODELS_ERROR", message: error.localizedDescription, details: nil))
                }
            }
        }
        else if call.method == "are_models_downloaded" {
            let isDownloaded = Au10tixLocalDataInferenceManager.isModelsDownloaded
            result(["downloaded": isDownloaded])
        }
        else if call.method == "models_action_state" {
            let state = Au10tixLocalDataInferenceManager.filesState
            // Convert enum to int based on case
            let stateValue: Int
            switch state {
            case .available: stateValue = 0
            case .downloading: stateValue = 1
            case .deleting: stateValue = 2
            case .warmingUp: stateValue = 3
            case .updating: stateValue = 4
            @unknown default: stateValue = 0
            }
            result(["state": stateValue])
        }
        else if call.method == "models_availability_status" {
            let status = Au10tixLocalDataInferenceManager.modelsStatus
            var statusDict: [String: Int] = [:]
            for (key, value) in status {
                let statusValue: Int
                switch value {
                case .downloaded: statusValue = 0
                case .missing: statusValue = 1
                @unknown default: statusValue = 1
                }
                statusDict[key] = statusValue
            }
            result(["status": statusDict])
        }
        else if call.method == "with_additional_feedback" {
            let enabled = (args["enabled"] as? Bool? ?? false) ?? false
            Au10tixLocalDataInferenceManager.withAdditionalFeedback = enabled
            result(["success": true])
        }
    }
    
    private func handleFECRequest(imagePath: String){
        guard let imageData = FileUtils.load(fileName: imagePath) else { return }
        session.getClassification(image: imageData){ response in
            switch response {
                case .success(let data):
                    guard
                        let jsonObject = try? JSONSerialization.jsonObject(with: data),
                        let jsonData = try? JSONSerialization.data(withJSONObject: jsonObject, options: .prettyPrinted),
                        let jsonString = String(data: jsonData, encoding: .utf8)
                    else {
                        self.sendErrorResult(msg: "Result parsing error", code: "FECError", details: nil)
                        return
                    }
                self.sendResult(msg: ["fec": ["classificationResult": jsonString]])
                case .failure(let error):
                self.sendErrorResult(msg: error.localizedDescription, code: "FECError", details: nil)
            }
        }
    }
    public override func getFeatureViewController(configs: UIComponentConfigs, args: [String : Any?], navigationDelegate: UIComponentViewControllerNavigationDelegate?) -> UIComponentBaseViewController? {
        if(isPOA){
            let vc = POAViewController(configs: configs, navigationDelegate: navigationDelegate)
            vc.poaDelegate = self
            return vc
        }else{
            let vc = SDCViewController(configs: configs, navigationDelegate: navigationDelegate)
            vc.sdcDelegate = self
            vc.isFrontSide = (args["isFrontSide"] as? Bool? ?? false) ?? false
            if let configDict = args["suspiciousBehaviorConfig"] as? [String: Any] {
                let suspiciousConfig = createSuspiciousBehaviorConfig(from: configDict)
                vc.suspiciousBehaviorConfig = suspiciousConfig
            }
            // Set local classification if provided
            if let localClassification = args["localClassification"] as? Bool {
                vc.localClassification = localClassification
            }
            return vc
        }
    }
    
    public override func getFeatureName() -> String {
        return isPOA ? SwiftSdkSdcFlutterPlugin.featureNamePoa : SwiftSdkSdcFlutterPlugin.featureName
    }
    
    //MARK: - Lifecycle
    
    init(registrar: FlutterPluginRegistrar){
        super.init()
        initChannel(with: self, registrar: registrar, channelName: SwiftSdkSdcFlutterPlugin.channelName, cameraViewType: SwiftSdkSdcFlutterPlugin.viewType, eventChannelName: SwiftSdkSdcFlutterPlugin.eventChannel)
    }
    
    deinit{
        self.session.stop()
        self.session.delegate = nil
    }
    
    //MARK: - SDC Delegates
    
    public func sdcSession(_ sdcSession: SDCSession, didFailWithError error: SDCSessionError) {
        sendErrorResult(msg: error.localizedDescription, code: isPOA ? "POASessionError" : "SDCSessionError", details: nil)
    }
    
    public func sdcSession(_ sdcSession: SDCSession, didTake image: Au10Image) {
        self.filePathForManual = FileUtils.saveToFile(image: image.uiImage)
        self.session.pauseCamera()
    }
    
    public func sdcSession(_ sdcSession: SDCSession, didProcess processingStatus: SDCProcessingStatus) {
        streamHandler.onUpdate(update: [getFeatureName() : ["status": getStatusCode(from: processingStatus)]])
    }
    
    public func sdcSession(_ sdcSession: SDCSession, didCapture image: Au10Image, croppedImage: Au10Image?, with processingStatus: SDCProcessingStatus) {
        //no-op
    }
    
    public func sdcSession(_ sdcSession: SDCSession, didDetect machineReadableCodes: [Au10MetadataMachineReadableCodeObject]) {
        //no-op
    }
    
    public func sdcSession(_ sdcSession: SDCSession, didFinish image: Au10Image, croppedImage: Au10Image?, with processingStatus: SDCProcessingStatus) {
        let suspiciousBehaviorDetected = processingStatus.suspiciousBehaviorDetection?.suspiciousBehavior ?? false
        self.session.stop()
        let filePath = FileUtils.saveToFile(image: image.uiImage)
        let filePathCropped = FileUtils.saveToFile(image: croppedImage?.uiImage ?? image.uiImage)
        sendResult(msg: [getFeatureName() : ["status": getStatusCode(from: processingStatus), "imagePath": filePath, "croppedFilePath": filePathCropped, "suspiciousBehaviorDetected": suspiciousBehaviorDetected]])
    }
    //MARK: - Helper Methods
    
    internal func getStatusCode(from processingStatus: SDCProcessingStatus) -> Int {
        switch processingStatus.sdcFeedback{
        case .badQuality:
            return 0
        case .good:
            return 1
        case .noIdFound:
            return 2
        case .tooFar:
            return 10
        case .tooClose:
            return 11
        case .outOfFrame:
            return 12
        default:
            return -1
        }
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
