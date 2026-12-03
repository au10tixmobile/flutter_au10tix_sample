package com.au10tix.sdk_core_flutter

import android.content.Context
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

class NativeViewFactory : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    var frameView: NativeFrameView? = null

    override fun create(context: Context?, viewId: Int, args: Any?): PlatformView {
        frameView = NativeFrameView(context!!)
        return frameView!!
    }
}