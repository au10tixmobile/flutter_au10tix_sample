package com.au10tix.sdk_core_flutter

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.util.Log
import android.view.ViewGroup
import com.au10tix.sdk.abstractions.FeatureManager
import com.au10tix.sdk.core.Au10xCore
import com.au10tix.sdk.core.comm.SessionCallback
import com.au10tix.sdk.protocol.Au10Update
import com.au10tix.sdk.protocol.FeatureSessionError
import com.au10tix.sdk.protocol.FeatureSessionResult
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.PluginRegistry
import java.io.File


abstract class SdkBasePlugin(
    private val cameraViewType: String = "",
    private val channelName: String,
    private val streamName: String? = null
) : MethodCallHandler, ActivityAware, PluginRegistry.ActivityResultListener {

    private var activityBinding: ActivityPluginBinding? = null
    protected lateinit var baseContext: Activity
    protected var featureManager: FeatureManager? = null
    protected var currentAsyncProcessCallback: MethodChannel.Result? = null
    private var cameraView: NativeViewFactory? = null
    private val streamHandler = SDKStreamUpdates()
    private lateinit var channel: MethodChannel
    protected lateinit var coreManager: Au10xCore
    private val sessionCallback = object : SessionCallback {
        override fun onSessionResult(sessionResult: FeatureSessionResult) {
            handleSessionResult(sessionResult)
        }

        override fun onSessionError(error: FeatureSessionError?) {
            handleSessionError(error)
        }

        override fun onSessionUpdate(captureFrameUpdate: Au10Update) {
            val updateResult = handleSessionUpdate(captureFrameUpdate)
            if (updateResult != null) {
                streamHandler.onUpdate(updateResult)
            }
        }
    }

    private fun handleSessionError(error: FeatureSessionError?) {
        if (error?.severity == "Warning") {
            streamHandler.onUpdate(
                mapOf(
                    "Warning" to mapOf(
                        "message" to error.errorMessage,
                        "errorCode" to error.errorCode
                    )
                )
            )
        } else {
            currentAsyncProcessCallback?.error(
                error?.errorCode.toString(), error?.errorTitle, error?.errorMessage
            )
        }
    }

    fun handleAttachToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, channelName)
        channel.setMethodCallHandler(this)
        if (cameraViewType.isNotEmpty()) {
            cameraView = NativeViewFactory()
            flutterPluginBinding.platformViewRegistry.registerViewFactory(
                cameraViewType, cameraView!!
            )
            EventChannel(
                flutterPluginBinding.binaryMessenger, streamName
            ).setStreamHandler(streamHandler)
        }
    }

    fun handleDetachFromEngine() {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        currentAsyncProcessCallback = result
        updateFeatureWithCallParams(call)
        when (call.method) {
            "start_session" -> {
                featureManager = getFeatureManagerInstance(baseContext)
                if (featureManager != null) startFeature(featureManager!!)
                else Log.e("failed", "featureManager is null")
            }

            "start_ui" -> {
                baseContext
                baseContext.startActivityForResult(getFeatureActivity(baseContext), UI_COMP_RESULT_CODE)
            }

            "stop_session" -> coreManager.stopSession()
            "capture" -> coreManager.captureStillImage()
            "upload" -> handleUpload(call.argument("imagePath") ?: "")
            else -> result.notImplemented()
        }
    }

    abstract fun updateFeatureWithCallParams(call: MethodCall)

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        activityBinding!!.addActivityResultListener(this)
        baseContext = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        //no-op
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        baseContext = binding.activity
    }

    override fun onDetachedFromActivity() {
        activityBinding?.removeActivityResultListener(this)
    }

    protected fun startFeature(featureManager: FeatureManager) {
        coreManager = Au10xCore.getInstance(baseContext)
        coreManager.startSession(
            featureManager, cameraView?.frameView!!.view as ViewGroup?, sessionCallback
        )
    }

    protected fun sendResult(value: Any?) {
        currentAsyncProcessCallback?.success(value)
        currentAsyncProcessCallback = null
    }

    protected fun handleUpload(imagePath: String) {
        coreManager.stopSession()
        coreManager.detectObjectInImage(
            getFeatureManagerInstance(baseContext), Uri.fromFile(File(imagePath)), sessionCallback
        )
    }

    open fun getFeatureManagerInstance(baseContext: Activity): FeatureManager? {
        return null
    }

    open fun handleSessionResult(sessionResult: FeatureSessionResult) {}
    open fun handleSessionUpdate(captureFrameUpdate: Au10Update): Map<String, Map<String, Int>>? {
        return null
    }

    open fun getFeatureActivity(baseContext: Activity): Intent? {
        return null
    }

    abstract fun getFeatureName(): String

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (resultCode == UI_COMP_RESULT_CODE) {
            sendResult(
                mapOf(
                    getFeatureName() to mapOf(
                        "status" to 200,
                        "message" to "${getFeatureName().uppercase()} UI Completed",
                        "imagePath" to data?.getStringExtra("imagePath"),
                        "croppedFilePath" to data?.getStringExtra("croppedFilePath"),
                        "videoPath" to data?.getStringExtra("videoPath")
                    )
                )
            )
            return true
        } else if (resultCode == 0) {
            sendResult(
                mapOf(
                    getFeatureName() to mapOf(
                        "status" to 201,
                        "message" to "User aborted session",
                    )
                )
            )
            return true
        }
        return false
    }

    class SDKStreamUpdates : EventChannel.StreamHandler, SDKUpdatesDelegate {
        private var _eventSink: EventChannel.EventSink? = null

        override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
            this._eventSink = events
        }

        override fun onCancel(arguments: Any?) {
            this._eventSink = null
        }

        override fun onUpdate(update: Any?) {
            this._eventSink?.success(update)
        }
    }

    interface SDKUpdatesDelegate {
        fun onUpdate(update: Any?)
    }

    companion object {
        const val UI_COMP_RESULT_CODE = 1212
    }
}