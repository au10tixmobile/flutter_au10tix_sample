package com.au10tix.sdk_vc_flutter

import android.app.Activity
import android.content.Intent
import android.util.Log
import com.au10tix.sdk.abstractions.FeatureManager
import com.au10tix.sdk.protocol.Au10Update
import com.au10tix.sdk.protocol.FeatureSessionResult
import com.au10tix.sdk_core_flutter.SDKHelper
import com.au10tix.sdk_core_flutter.SdkBasePlugin
import com.au10tix.voiceconsent.VoiceConsentFeatureManager
import com.au10tix.voiceconsent.IDLivenessFeatureManager
import com.au10tix.voiceconsent.VideoSessionFeatureManager
import com.au10tix.voiceconsent.VoiceConsentResult
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class SdkVCFlutterPlugin : FlutterPlugin, SdkBasePlugin(
    cameraViewType = "au10tixCameraViewVC",
    channelName = "sdk_vc_flutter",
    streamName = "sdk_vc_flutter/stream"
) {

    private var serviceType: String = FEATURE_NAME
    private var config: String? = null
    private var vcSessionTime: Double? = null
    private var consentText: String? = null

    // Video Session parameters
    private var selfieDuration: Double? = null
    private var idDuration: Double? = null

    // ID Thickness parameters
    private var showConsent: Boolean? = null
    private var frontDuration: Double? = null
    private var backDuration: Double? = null
    private var tiltedDuration: Double? = null
    private var instructionsDuration: Double? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        currentAsyncProcessCallback = result
        when (call.method) {
            "start_ui" -> {
                serviceType = FEATURE_NAME
                updateFeatureWithCallParams(call)
                baseContext.startActivityForResult(getFeatureActivity(baseContext), UI_COMP_RESULT_CODE)
            }
            "start_video_session" -> {
                serviceType = FEATURE_NAME_VS
                updateFeatureWithCallParams(call)
                baseContext.startActivityForResult(getFeatureActivity(baseContext), UI_COMP_RESULT_CODE)
            }
            "start_id_thickness" -> {
                serviceType = FEATURE_NAME_ID
                updateFeatureWithCallParams(call)
                baseContext.startActivityForResult(getFeatureActivity(baseContext), UI_COMP_RESULT_CODE)
            }
            else -> super.onMethodCall(call, result)
        }
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        handleAttachToEngine(binding)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        handleDetachFromEngine()
    }

    override fun getFeatureActivity(baseContext: Activity): Intent {
        val intent = when (serviceType) {
            FEATURE_NAME -> Intent(baseContext, VCUIActivity::class.java)
            FEATURE_NAME_VS -> Intent(baseContext, VSUIActivity::class.java)
            FEATURE_NAME_ID -> Intent(baseContext, IDLivenessUIActivity::class.java)
            else -> Intent(baseContext, VCUIActivity::class.java)
        }

        intent.putExtra("uiConfig", config)

        // Voice Consent parameters
        vcSessionTime?.let { intent.putExtra("vcSessionTime", it) }
        consentText?.let { intent.putExtra("consentText", it) }

        // Video Session parameters
        selfieDuration?.let { intent.putExtra("selfieDuration", it) }
        idDuration?.let { intent.putExtra("idDuration", it) }

        // ID Thickness parameters
        showConsent?.let { intent.putExtra("showConsent", it) }
        frontDuration?.let { intent.putExtra("frontDuration", it) }
        backDuration?.let { intent.putExtra("backDuration", it) }
        tiltedDuration?.let { intent.putExtra("tiltedDuration", it) }
        instructionsDuration?.let { intent.putExtra("instructionsDuration", it) }

        return intent
    }

    override fun getFeatureName() = FEATURE_NAME

    override fun updateFeatureWithCallParams(call: MethodCall) {
        config = call.argument("uiConfig") ?: ""

        // Voice Consent parameters
        vcSessionTime = call.argument<Double>("vcSessionTime")
        consentText = call.argument<String>("consentText")

        // Video Session parameters
        selfieDuration = call.argument<Double>("selfieDuration")
        idDuration = call.argument<Double>("idDuration")

        // ID Thickness parameters
        showConsent = call.argument<Boolean>("showConsent")
        frontDuration = call.argument<Double>("frontDuration")
        backDuration = call.argument<Double>("backDuration")
        tiltedDuration = call.argument<Double>("tiltedDuration")
        instructionsDuration = call.argument<Double>("instructionsDuration")
    }

    override fun getFeatureManagerInstance(baseContext: Activity): FeatureManager {
        return when (serviceType) {
            FEATURE_NAME -> {
                SDKHelper.getFeature(
                    VC_FM, baseContext
                ) as VoiceConsentFeatureManager
            }
            FEATURE_NAME_ID -> {
                SDKHelper.getFeature(
                    ID_FM, baseContext
                ) as IDLivenessFeatureManager
            }
            FEATURE_NAME_VS -> {
                SDKHelper.getFeature(
                    VS_FM, baseContext
                ) as VideoSessionFeatureManager
            }
            else -> {
                SDKHelper.getFeature(
                    VC_FM, baseContext
                ) as VoiceConsentFeatureManager
            }
        }
    }

    override fun handleSessionResult(sessionResult: FeatureSessionResult) {
        sendResult(mapOf("vc" to mapOf("videoPath" to (sessionResult as VoiceConsentResult).uri)))
    }

    override fun handleSessionUpdate(captureFrameUpdate: Au10Update): Map<String, Map<String, Int>>? {
        return null
    }

    companion object {
        private const val FEATURE_NAME = "vc"
        private const val FEATURE_NAME_ID = "idLiveness"
        private const val FEATURE_NAME_VS = "vs"
        const val VC_FM = "com.au10tix.voiceconsent.VoiceConsentFeatureManager"
        const val VS_FM = "com.au10tix.voiceconsent.VideoSessionFeatureManager"
        const val ID_FM = "com.au10tix.voiceconsent.IDLivenessFeatureManager"
    }
}
