import Flutter
import UIKit
import Au10tixCore
import Au10tixBaseUI

public class SwiftSdkCoreFlutterPlugin: SdkBasePlugin, FlutterPlugin {
    
    static var channelName = "com.au10tix.fluttersdk"
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        // Set Au10tix host when plugin loads
         Au10Mirror.perform(
            shared: Au10tix.shared,
            selector: "setAu10tixHostWithHost:",
            with: "flutter"
        )
        SwiftSdkCoreFlutterPlugin(registrar: registrar)
    }
    
    init(registrar: FlutterPluginRegistrar){
        super.init()
        super.initChannel(with: self, registrar: registrar, channelName: SwiftSdkCoreFlutterPlugin.channelName)
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        self.result = result
        if call.method == "init" {
            prepareSdk(call: call)
        }
        else if call.method == "send_request" {
            sendWorkflowRequest()
        }
        else if call.method == "updatePhotoForComparison" {
            updatePhotoForComparison(call: call)
        }
        else if call.method == "destroy" {
            destroy()
        }
        else if call.method == "isOfflineMode" {
            checkOfflineMode()
        }
        else if call.method == "isPrepared" {
            checkPrepared()
        }
        else if call.method == "clearCache" {
            //Not relevant for IOS
        }
        else if call.method == "clearDynamicAssetsCache" {
            clearDynamicAssetsCache()
        }
        else if call.method == "getSessionId" {
            getSessionId()
        }
        else if call.method == "getNativeSdkVersion" {
            getNativeSdkVersion()
        }
        else if call.method == "analyzePotentialRisks" {
            analyzePotentialRisks()
        }
    }
    
    func prepareSdk(call: FlutterMethodCall) {
        let args = call.arguments as? [String: Any?] ?? [:]
        
        let workflowData = args["workflowData"] as? String? ?? ""
        guard let workflowData = workflowData else {
            return
        }

        if let workflowData = workflowData.data(using: .utf8) {
            do {
                let response = try JSONDecoder().decode(Au10tixWorkflow.self, from: workflowData)
                Au10tix.shared.updateWorkflowWrapper(response)
                Au10tix.shared.prepare(){ result in
                    switch result {
                    case .success:
                        let success:[String: Any] = ["init" : "Session Prepared Successfully"]
                        self.sendResult(msg: success)
                    case .failure(let error):
                        self.sendErrorResult(msg: "Failed to Prepare Session", code: "prepareError", details: error.localizedDescription)
                    }
                }
            } catch {
                print("Error decoding JSON: \(error)")
            }
        } else {
            print("Invalid JSON string")
        }

    }
    
    func updatePhotoForComparison(call: FlutterMethodCall) {
        let args = call.arguments as? [String: Any?] ?? [:]
        
        guard let imageBytes = args["imageBytes"] as? FlutterStandardTypedData else {
            sendErrorResult(msg: "Image bytes not provided", code: "MISSING_IMAGE", details: nil)
            return
        }
        
        let data = imageBytes.data
        
        // Use Au10tixCore MediaService to update photo for comparison
        do {
            try MediaService().updatePhotoForComparison(data)
            let success: [String: Any] = [
                "success": true,
                "message": "Photo updated for comparison on iOS"
            ]
            sendResult(msg: success)
        } catch {
            sendErrorResult(msg: "Failed to update photo for comparison", code: "MEDIA_SERVICE_ERROR", details: error.localizedDescription)
        }
    }
    
    func sendWorkflowRequest(){
        Au10tixBackendKit.shared.uploadAllMedias(){ error in
            if error == nil {
                Au10tixBackendKit.shared.beginProcessing { result in
                    switch result {
                    case .failure(let error):
                        let success:[String: Any] = ["beKit" : ["message" : "Send request failed", "error" : error.localizedDescription]]
                        self.sendResult(msg: success)
                    case .success(let id):
                        let success:[String: Any] = ["beKit" : ["message" : "Send request success"]]
                        self.sendResult(msg: success)
                    }
                }
            }
            else{
                let success:[String: Any] = ["beKit" : ["message" : "Send request failed", "error" : "Failed to upload media files"]]
                self.sendResult(msg: success)
            }
        }
    }
    
    func destroy() {
        Au10tix.clearSession()
        sendResult(msg: true)
    }
    
    func checkOfflineMode() {
        let isOffline = Au10tix.shared.offline
        sendResult(msg: isOffline)
    }
    
    func checkPrepared() {
        let isActive = Au10tix.shared.isActive
        sendResult(msg: isActive)
    }
    
    func getSessionId() {
        let sessionId = Au10tix.shared.workflowWrapper?.sessionToken?.sessionId ?? ""
        sendResult(msg: sessionId)
    }
    
    func getNativeSdkVersion() {
        let version = Au10tix.getSDKVersion()
        sendResult(msg: version)
    }
    
    func analyzePotentialRisks() {
        let risks = DeviceSniffer.analyzePotentialRisks()
        let riskNames: [String] = risks.map { $0.rawValue }
        sendResult(msg: riskNames)
    }
    
    func clearDynamicAssetsCache() {
        DynamicUIImageManager.shared.clearCache()
        DynamicFontManager.shared.clearCache()
        sendResult(msg: true)
    }
}
