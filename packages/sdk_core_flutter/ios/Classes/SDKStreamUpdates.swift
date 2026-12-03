//
//  SDKStreamUpdates.swift
//  sdk_core_flutter
//
//  Created by Shai Herman on 15/05/2022.
//

import Foundation

public class SDKStreamUpdates : NSObject, FlutterStreamHandler, SDKUpdatesDelegate {
    private var eventSink: FlutterEventSink?
    public func onUpdate(update: Any?) {
        guard let eventSink = self.eventSink else { return }
        eventSink(update)
    }
    
    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = events
        return nil
    }
    
    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.eventSink = nil
        return nil
    }
}

public protocol SDKUpdatesDelegate {
    func onUpdate(update: Any?)
}
