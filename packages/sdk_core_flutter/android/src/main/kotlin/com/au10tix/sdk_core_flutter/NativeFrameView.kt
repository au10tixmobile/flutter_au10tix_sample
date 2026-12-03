package com.au10tix.sdk_core_flutter

import android.content.Context
import android.view.Gravity
import android.view.View
import android.widget.FrameLayout
import androidx.core.content.ContextCompat
import io.flutter.plugin.platform.PlatformView

class NativeFrameView(context: Context) : PlatformView {
    private val frameLayout: FrameLayout = FrameLayout(context)
    override fun getView(): View {
        return frameLayout
    }

    override fun dispose() {
    }

    init {
        frameLayout.foregroundGravity = Gravity.CENTER
        frameLayout.setBackgroundColor(ContextCompat.getColor(context, com.au10tix.sdk.ui.R.color.au10_black))
    }
}