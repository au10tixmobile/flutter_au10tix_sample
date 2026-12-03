import Flutter
import UIKit
import sdk_core_flutter
import Au10tixCore
import Au10tixNFCPassportUI
import Au10tixNFCPassportKit
import Au10tixBaseUI

public class SwiftSdkNfcFlutterPlugin: SdkBasePlugin, FlutterPlugin, NFCPassportSessionDelegate, NFCPassportSessionDataSource {
    
    static var channelName = "sdk_nfc_flutter"
    static var eventChannel = "sdk_nfc_flutter/stream"
    static var viewType = "Au10tixNFCCameraView"
    private static var featureName = "passport"
    private static var featureNameID = "nfc"
    private var isUI = false
    private var isID: Bool = false
    private var scannedMRZ: String?
    private var capturedFrame: CIImage?
    private lazy var nfcSession: NFCPassportSession = {
        let session = NFCPassportSession()
        session.dataSource = self  // Set the datasource
        return session
    }()
    
    // Status codes matching Dart side
    private let statusSearchingMrz = 0
    private let statusSearchingNfc = 1
    private let statusAuthenticating = 2
    
    //MARK: - Flutter plugin
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        SwiftSdkNfcFlutterPlugin(registrar: registrar)
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        self.result = result
        let args = call.arguments as? [String: Any?] ?? [:]
        self.isID = (args["isID"] as? Bool? ?? false) ?? false
        
        if call.method == "start_session" {
            self.nfcSession.delegate = self
            self.isUI = false
            startSession(for: nfcSession)
        }
        else if call.method == "start_ui" {
            isUI = true
            startUI(with: args)
        }
        else if call.method == "stop_session" {
            self.nfcSession.stop()
        }
        else if call.method == "is_nfc_available" {
            handleIsNfcAvailable(result: result)
        }
        else if call.method == "resume_nfc_scan" {
            self.nfcSession.resumeCamera()
        }
        else if call.method == "getStatusText" {
            handleGetStatusText(call, result: result)
        }
    }
    
    public override func getFeatureViewController(configs: UIComponentConfigs, args: [String : Any?], navigationDelegate: UIComponentViewControllerNavigationDelegate?) -> UIComponentBaseViewController? {
        let vc = NFCViewController(configs: configs, navigationDelegate: navigationDelegate)
        vc.nfcDelegate = self
        
        // Set scanner type if provided
        if let scannerTypeString = args["scannerType"] as? String {
            vc.nfcScannerType = scannerTypeString == "sdc" ? NFCScannerType.sdc : NFCScannerType.mrz
        }
        
        return vc
    }
    
    public override func getFeatureName() -> String {
        return isID ? SwiftSdkNfcFlutterPlugin.featureNameID : SwiftSdkNfcFlutterPlugin.featureName
    }
    
    //MARK: - Lifecycle
    
    init(registrar: FlutterPluginRegistrar){
        super.init()
        initChannel(with: self, registrar: registrar, channelName: SwiftSdkNfcFlutterPlugin.channelName, cameraViewType: SwiftSdkNfcFlutterPlugin.viewType, eventChannelName: SwiftSdkNfcFlutterPlugin.eventChannel)
    }
    
    deinit{
        self.nfcSession.stop()
        self.nfcSession.delegate = nil
    }
    
    //MARK: - NFCPassportSessionDelegate
    
    public func nfcPassportSession(_ nfcPassportSession: NFCPassportSession, didScan passportMRZ: String, in frame: CIImage) {
        self.scannedMRZ = passportMRZ
        self.capturedFrame = frame
        
        // In non-UI mode, manually trigger NFC reading after MRZ detection
        // In UI mode, the NFCViewController handles this automatically
        if !isUI {
            self.nfcSession.readNFC(with: passportMRZ)
        }
    }
    
    public func nfcPassportSession(_ nfcPassportSession: NFCPassportSession, didIndicate extractionProgress: String, of extractionPhase: String?) {
        // Send progress update through stream handler
        // Use extractionProgress (not extractionPhase) as it contains the actual status string
        let statusCode = getStatusCode(from: extractionProgress)
        streamHandler.onUpdate(update: [getFeatureName() : ["status": statusCode, "progress": extractionProgress]])
    }
    
    public func nfcPassportSession(_ nfcPassportSession: NFCPassportSession, didExtract nfcInfo: PassportInformation) {
        
        self.nfcSession.stop()
        
        // Convert PassportInformation to result
        let sessionResult = NFCSessionResult(from: nfcInfo, mrzString: scannedMRZ, capturedImage: capturedFrame)
        
        let filePath = sessionResult.imagePath
        let croppedFilePath = sessionResult.croppedImagePath
        
        var resultMap: [String: Any] = [
            "status": 1,
            "nfcScanned": sessionResult.isNfcScanned,
            "message": "NFC scan completed successfully"
        ]
        
        if let imagePath = filePath {
            resultMap["imagePath"] = imagePath
        }
        
        if let croppedImagePath = croppedFilePath {
            resultMap["croppedFilePath"] = croppedImagePath
        }
        
        if let bacKey = sessionResult.bacKey {
            resultMap["bacKey"] = bacKey
        }
        
        if let mrzData = sessionResult.mrzData {
            resultMap["mrzData"] = mrzData
        }
        
        if let documentNumber = sessionResult.documentNumber {
            resultMap["documentNumber"] = documentNumber
        }
        
        if let personalData = sessionResult.personalData {
            resultMap["personalData"] = personalData
        }
        
        if isUI {
            // Store result for UI mode
            uiResult = [getFeatureName() : resultMap]
            // Send result back to Flutter (this will trigger completion)
            sendResult(msg: [getFeatureName() : resultMap])
        } else {
            sendResult(msg: [getFeatureName() : resultMap])
        }
    }
    
    public func nfcPassportSession(_ nfcPassportSession: NFCPassportSession, didFailWith error: NFCPassportSessionError) {
        self.nfcSession.stop()

        let code: String
        switch error {
        case .documentExpired:
            code = "NFCDocumentExpired"
        default:
            code = "NFCSessionError"
        }
        sendErrorResult(msg: error.localizedDescription, code: code, details: nil)
    }
    
    public func nfcPassportSession(_ nfcPassportSession: NFCPassportSession, didIndicate dataGroupsFound: [String]) {
        // Optionally handle data groups found
    }
    
    // MARK: - Helper Methods
    
    private func handleIsNfcAvailable(result: @escaping FlutterResult) {        
        // Check NFC availability using the existing session instance
        let isAvailable = self.nfcSession.isAvailable
        
        result(isAvailable)
    }
    
    private func handleGetStatusText(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let statusCode = args["status"] as? Int else {
            result(FlutterError(code: "INVALID_ARGUMENT", message: "Status code is required", details: nil))
            return
        }
        
        let statusText = NfcStatusMapper.getStatusText(for: statusCode)
        result(statusText)
    }
    
    private func getStatusCode(from extractionProgress: String?) -> Int {
        guard let progress = extractionProgress else { return NfcStatusMapper.STATUS_SEARCHING_MRZ }
        
        // Map extraction progress strings to status codes using NfcStatusMapper constants
        let progressUpper = progress.uppercased()
        
        if progressUpper.contains("STATUS_SEARCHING_NFC") || progressUpper.contains("WAITING") {
            return NfcStatusMapper.STATUS_SEARCHING_NFC
        } else if progressUpper.contains("STATUS_AUTHENTICATING") || progressUpper.contains("AUTHENTICATING") {
            return NfcStatusMapper.STATUS_AUTHENTICATING
        } else if progressUpper.contains("STATUS_EXTRACTING_DG1") || progressUpper.contains("DG1") {
            return NfcStatusMapper.STATUS_EXTRACTING_DG1
        } else if progressUpper.contains("STATUS_EXTRACTING_DG2") || progressUpper.contains("DG2") {
            return NfcStatusMapper.STATUS_EXTRACTING_DG2
        } else if progressUpper.contains("STATUS_EXTRACTING_DG7") || progressUpper.contains("DG7") {
            return NfcStatusMapper.STATUS_EXTRACTING_DG7
        } else if progressUpper.contains("STATUS_EXTRACTING_DG11") || progressUpper.contains("DG11") {
            return NfcStatusMapper.STATUS_EXTRACTING_DG11
        } else if progressUpper.contains("STATUS_EXTRACTING_DG12") || progressUpper.contains("DG12") {
            return NfcStatusMapper.STATUS_EXTRACTING_DG12
        } else if progressUpper.contains("STATUS_EXTRACTING_DG13") || progressUpper.contains("DG13") {
            return NfcStatusMapper.STATUS_EXTRACTING_DG13
        } else if progressUpper.contains("STATUS_CHIP_AUTHENTICATION") || progressUpper.contains("CHIP") {
            return NfcStatusMapper.STATUS_CHIP_AUTHENTICATION
        } else if progressUpper.contains("MRZ") || progressUpper.contains("GATHERING") {
            return NfcStatusMapper.STATUS_SEARCHING_MRZ
        } else {
            return NfcStatusMapper.STATUS_SEARCHING_MRZ
        }
    }
}

// MARK: - NFCPassportSessionDataSource
extension SwiftSdkNfcFlutterPlugin {
    
    public func passportNFCReaderMessageForSearchingNFC() -> String {
        return "Waiting for Passport"
    }
    
    public func passportNFCReaderMessageForChipAuthentication(with progress: Int) -> String {
        return "Authenticating Chip: \(progress)%"
    }
    
    public func passportNFCReaderMessageFor(reading dataGroup: String, with progress: Int) -> String {
        // Extract the DG number from strings like "STATUS_EXTRACTING_DG2" or "DG2"
        let dgNumber = dataGroup.replacingOccurrences(of: "STATUS_EXTRACTING_", with: "")
                                .replacingOccurrences(of: "_", with: " ")
        return "Extracting \(dgNumber): \(progress)%"
    }
    
    public func passportNFCReaderMessageForAuthenticatingPassport(with progress: Int) -> String {
        return "Authenticating the Passport: \(progress)%"
    }
}
