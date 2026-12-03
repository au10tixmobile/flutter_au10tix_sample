//
//  SdkBasePlugin.swift
//  sdk_core_flutter
//
//  Created by Shai Herman on 04/05/2022.
//

import Foundation
import Flutter
import Au10tixCore
import Au10tixBaseUI

@objc open class SdkBasePlugin : NSObject, UIComponentViewControllerNavigationDelegate {
    
    public var result: FlutterResult?
    public var factory: FLNativeViewFactory?
    public var eventChannel: FlutterEventChannel?
    public var streamHandler = SDKStreamUpdates()
    public var uiResult: Any?
    
    //MARK: Base Methods
    
    public func initChannel(with instance: FlutterPlugin, registrar: FlutterPluginRegistrar, channelName: String, cameraViewType: String = "", eventChannelName: String? = nil) {
        let channel = FlutterMethodChannel(name: channelName, binaryMessenger: registrar.messenger())
        registrar.addMethodCallDelegate(instance, channel: channel)
        
        if !cameraViewType.isEmpty {
            self.factory = FLNativeViewFactory(messenger: registrar.messenger())
            registrar.register(factory!, withId: cameraViewType)
            if let eventChannelName = eventChannelName {
                self.eventChannel = FlutterEventChannel(name: eventChannelName, binaryMessenger: registrar.messenger())
                self.eventChannel?.setStreamHandler(streamHandler)
            }
        }
    }
    
    public func startSession(for session: Au10tixSession){
        guard let previewView = self.factory?.view?.view() else { return }
        
        session.start(previewView: previewView, refresh: false) { result in
            switch result {
            case .success(let sessionID):
                print(sessionID)
            case .failure(let error):
                print(error.localizedDescription)
            }
        }
    }
    
    public func startUI(with args: [String : Any?]){
        let configs = setConfigs(with: args)
        guard let windowVC = activeRootViewController() else { return }
        if let viewController = getFeatureViewController(configs: configs, args: args, navigationDelegate: self){
            viewController.modalPresentationStyle = .fullScreen
            windowVC.present(viewController, animated: true)
        }
    }

    private func activeRootViewController() -> UIViewController? {
        if #available(iOS 13.0, *) {
            let scene = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .first(where: { $0.activationState == .foregroundActive })
                ?? UIApplication.shared.connectedScenes
                    .compactMap { $0 as? UIWindowScene }
                    .first
            if let rootVC = scene?.windows.first(where: { $0.isKeyWindow })?.rootViewController {
                return rootVC
            }
        }
        return UIApplication.shared.delegate?.window??.rootViewController
    }
    
    private func setConfigs(with args: [String : Any?]) -> UIComponentConfigs{
        let uiConfig = args["uiConfig"] as? String? ?? ""
        guard let uiConfig = uiConfig else {
            return UIComponentConfigs()
        }
        let jsonData = uiConfig.data(using: .utf8)!
        do {
            if let json = try JSONSerialization.jsonObject(with: jsonData) as? [String: Any] {
                let showCloseButton = json["showCloseButton"] as? Bool ?? true
                let showIntroScreen = json["showIntroScreen"] as? Bool ?? true
                let showPrimaryButton = json["showPrimaryButton"] as? Bool ?? true
                let canUpload = json["canUpload"] as? Bool ?? true
                return UIComponentConfigs (showCloseButton: showCloseButton,
                                                  showPrimaryButton: showPrimaryButton,
                                                  canUploadImage: canUpload,
                                                  shouldDisplayIntro:showIntroScreen)
            }else {
                return UIComponentConfigs()
            }
        } catch {
            print("Error parsing JSON: \(error)")
            return UIComponentConfigs()
        }
    }
    
    public func sendResult(msg resultMsg: Any){
        guard let result = self.result else { return }
        result(resultMsg)
    }
    
    public func sendErrorResult(msg resultMsg: String, code: String, details: String?){
        guard let result = self.result else { return }
        result(FlutterError(code: code,
                            message: resultMsg,
                            details: details))
    }
    
    //MARK: Abstract Methods
    
    open func getFeatureViewController(configs: Au10tixBaseUI.UIComponentConfigs, args: [String : Any?], navigationDelegate: Au10tixBaseUI.UIComponentViewControllerNavigationDelegate?) -> Au10tixBaseUI.UIComponentBaseViewController? { return nil
    }
    
    open func getFeatureName() -> String? { return nil }
    
    //MARK: UI Comps Interface
    
    public func uiComponentViewControllerDidFinish(_ controller: UIComponentBaseViewController) {
        if let uiMsg = self.uiResult {
            sendResult(msg: uiMsg)
        }
        controller.dismiss(animated: true)
    }
    
    public func uiComponentViewControllerDidPressClose(_ controller: UIComponentBaseViewController) {
        sendResult(msg: [getFeatureName() : ["status": 201, "message": "User aborted session"]])
        controller.dismiss(animated: true)
    }
}
