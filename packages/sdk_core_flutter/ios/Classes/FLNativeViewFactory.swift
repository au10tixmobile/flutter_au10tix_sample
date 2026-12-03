//
//  FLNativeViewFactory.swift
//  sdk_plugin
//
//  Created by Shai Herman on 07/04/2022.
//

import Flutter
import UIKit

public class FLNativeViewFactory: NSObject, FlutterPlatformViewFactory {
    private var messenger: FlutterBinaryMessenger
    public var view: FLNativeView?
    
    public init(messenger: FlutterBinaryMessenger) {
        self.messenger = messenger
        super.init()
    }

    public func create(
        withFrame frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?
    ) -> FlutterPlatformView {
        self.view = FLNativeView(
            frame: frame,
            viewIdentifier: viewId,
            arguments: args,
            binaryMessenger: messenger)
        return self.view!
    }
    
    public func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
          return FlutterStandardMessageCodec.sharedInstance()
    }
}

public class FLNativeView: NSObject, FlutterPlatformView {
    let frame: CGRect
    let viewId: Int64
    private var _view: UIView
    init(
        frame: CGRect,
        viewIdentifier viewId: Int64,
        arguments args: Any?,
        binaryMessenger messenger: FlutterBinaryMessenger?
    ) {
        self.frame = frame
        self.viewId = viewId
        
        guard let params = args as? Dictionary<String, Any> else {
            _view = UIView()
            super.init()
            return
            
        }
        let width = CGFloat((params["width"] as? NSNumber)?.floatValue ?? 0)
        let height = CGFloat((params["height"] as? NSNumber)?.floatValue ?? 0)
        _view = UIView(frame: CGRect(x: 0, y: 0, width: width, height: height))
        
        super.init()
    }

    public func view() -> UIView {
        return _view
    }
}
