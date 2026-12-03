import Flutter
import UIKit
import sdk_core_flutter
import Au10tixCore
import Au10tixBaseUI
import Au10tixVoiceConsentUI

public class SwiftSdkVcFlutterPlugin: SdkBasePlugin, FlutterPlugin, VCSessionDelegate {
    
    static var channelName = "sdk_vc_flutter"
    static var viewType = "au10tixCameraViewVC"
    static var eventChannelName = "sdk_vc_flutter_events"
    private static var featureName = "vc"
    
    //MARK: - Flutter plugin
    
    public static func register(with registrar: FlutterPluginRegistrar) {
        _ = SwiftSdkVcFlutterPlugin(registrar: registrar)
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        self.result = result
        let args = call.arguments as? [String: Any?] ?? [:]
        
        if call.method == "start_ui" {
            startUI(with: args)
        } else if call.method == "start_video_session" {
            handleVideoSession(args: args, result: result)
        } else if call.method == "start_id_thickness" {
            handleIDThickness(args: args, result: result)
        }
    }
    
    private func handleVideoSession(args: [String: Any?], result: @escaping FlutterResult) {
        // Use same config creation as startUI
        let configs = createConfigs(with: args)
        
        let vc = VSViewController(configs: configs, navigationDelegate: self)
        vc.vcDelegate = self
        
        // Set consent text if provided
        if let consentText = args["consentText"] as? String {
            vc.consentText = consentText
        }

        if let showConsent = args["showConsent"] as? Bool {
            vc.showConsent = showConsent
        }

        // Set selfie duration (voice session time)
        if let selfieDuration = args["selfieDuration"] as? Double {
            vc.vcSessionTime = selfieDuration
        }
        
        // Set ID duration
        if let idDuration = args["idDuration"] as? Double {
            vc.idSessionTime = idDuration
        }
        
        presentViewController(vc)
    }
    
    private func handleIDThickness(args: [String: Any?], result: @escaping FlutterResult) {
        // Use same config creation as startUI
        let configs = createConfigs(with: args)
        
        let vc = IDLivenessViewController(configs: configs, navigationDelegate: self)
        vc.vcDelegate = self
        
        // Set show consent
        if let showConsent = args["showConsent"] as? Bool {
            vc.showConsent = showConsent
        }
        
        // Set front duration
        if let frontDuration = args["frontDuration"] as? Double {
            vc.frontTime = frontDuration
        }
        
        // Set back duration
        if let backDuration = args["backDuration"] as? Double {
            vc.backTime = backDuration
        }
        
        // Set tilted duration
        if let tiltedDuration = args["tiltedDuration"] as? Double {
            vc.tiltedTime = tiltedDuration
        }
        
        // Set instructions duration
        if let instructionsDuration = args["instructionsDuration"] as? Double {
            vc.instructionsDuration = instructionsDuration
        }
        
        presentViewController(vc)
    }
    
    private func createConfigs(with args: [String: Any?]) -> UIComponentConfigs {
        guard let uiConfig = args["uiConfig"] as? String, !uiConfig.isEmpty,
              let jsonData = uiConfig.data(using: .utf8) else {
            return UIComponentConfigs()
        }
        do {
            if let json = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any] {
                let showCloseButton = json["showCloseButton"] as? Bool ?? true
                let showIntroScreen = json["showIntroScreen"] as? Bool ?? true
                let showPrimaryButton = json["showPrimaryButton"] as? Bool ?? true
                let canUpload = json["canUpload"] as? Bool ?? true
                return UIComponentConfigs(showCloseButton: showCloseButton,
                                         showPrimaryButton: showPrimaryButton,
                                         canUploadImage: canUpload,
                                         shouldDisplayIntro: showIntroScreen)
            } else {
                return UIComponentConfigs()
            }
        } catch {
            print("Error parsing JSON: \\(error)")
            return UIComponentConfigs()
        }
    }
    
    private func presentViewController(_ viewController: UIComponentBaseViewController) {
        guard let windowVC = UIApplication.shared.delegate?.window??.rootViewController else {
            result?(FlutterError(code: "NO_ROOT_VC",
                                message: "No root view controller available",
                                details: nil))
            return
        }
        viewController.modalPresentationStyle = .fullScreen
        windowVC.present(viewController, animated: true)
    }
    
    public override func getFeatureViewController(configs: UIComponentConfigs, args: [String : Any?], navigationDelegate: UIComponentViewControllerNavigationDelegate?) -> UIComponentBaseViewController? {
        let vc = VCViewController(configs: configs, navigationDelegate: navigationDelegate)
        vc.vcDelegate = self
        
        // Set session time if provided (5-30 seconds, default 20)
        if let vcSessionTime = args["vcSessionTime"] as? Double {
            vc.vcSessionTime = vcSessionTime
        }
        
        // Set consent text if provided
        if let consentText = args["consentText"] as? String {
            vc.consentText = consentText
        }

        if let showConsent = args["showConsent"] as? Bool {
            vc.showConsent = showConsent
        }

        return vc
    }
    
    public override func getFeatureName() -> String {
        return SwiftSdkVcFlutterPlugin.featureName
    }
    
    //MARK: - Lifecycle
    
    init(registrar: FlutterPluginRegistrar){
        super.init()
        initChannel(with: self, registrar: registrar, channelName: SwiftSdkVcFlutterPlugin.channelName, cameraViewType: SwiftSdkVcFlutterPlugin.viewType, eventChannelName: SwiftSdkVcFlutterPlugin.eventChannelName)
    }
    
    //MARK: - VCSession Delegates
    
    public func vcSession(_ vcSession: VCSession, didFailWith error: VCSessionError) {
        var errorMessage = "Voice Consent Error"
        var errorCode = "VCSessionError"
        
        switch error {
        case .timedout:
            errorMessage = "Session timed out"
            errorCode = "VCSessionTimeout"
        case .sessionTokenExpired:
            errorMessage = "Session token expired"
            errorCode = "VCSessionTokenExpired"
        case .captureVideo:
            errorMessage = "Failed to capture video"
            errorCode = "VCCaptureVideoError"
        @unknown default:
            errorMessage = "Unknown voice consent error"
            errorCode = "VCSessionUnknownError"
        }
        
        uiResult = [getFeatureName() : ["status": 500, "message": errorMessage, "code": errorCode]]
    }
    
    public func vcSession(_ vcSession: VCSession, didCapture videoUrl: URL) {
        let videoPath = videoUrl.path
        uiResult = [getFeatureName() : ["status": 200, "message": "Voice Consent UI Completed", "videoPath": videoPath]]
    }
}
