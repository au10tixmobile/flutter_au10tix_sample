package com.au10tix.sdk_pfl_flutter

import android.app.Activity
import android.content.Intent
import com.au10tix.sdk.security.config.SuspiciousConfig
import androidx.fragment.app.FragmentActivity
import com.au10tix.faceliveness.FaceLivenessFeatureManager
import com.au10tix.faceliveness.FaceLivenessResult
import com.au10tix.faceliveness.FaceLivenessUpdate
import com.au10tix.faceliveness.LivenessCallback
import com.au10tix.sdk.abstractions.FeatureManager
import com.au10tix.sdk.protocol.Au10Update
import com.au10tix.sdk.protocol.FeatureSessionError
import com.au10tix.sdk.protocol.FeatureSessionResult
import com.au10tix.sdk.service.OnFeatureRequirementsFulfilled
import com.au10tix.sdk_core_flutter.SDKHelper
import com.au10tix.sdk_core_flutter.SdkBasePlugin
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import android.util.Log

/** SdkPflFlutterPlugin */
class SdkPflFlutterPlugin : FlutterPlugin, SdkBasePlugin(
        cameraViewType = "au10tixCameraViewPFL",
        channelName = "sdk_pfl_flutter",
        streamName = "sdk_pfl_flutter/stream"
    ) {

    private lateinit var sessionResult: FaceLivenessResult
    private var config: String? = null
    private var isF2F: Boolean = false
    private var shouldEnableMicrophone: Boolean = true
    private var suspiciousConfig: SuspiciousConfig? = SuspiciousConfig()

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        handleAttachToEngine(binding)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        handleDetachFromEngine()
    }

    override fun getFeatureManagerInstance(baseContext: Activity): FeatureManager {
        val fm = SDKHelper.getFeature(
            "com.au10tix.faceliveness.FaceLivenessFeatureManager",
            baseContext
        ) as FaceLivenessFeatureManager
        fm.isF2F = isF2F
        fm.suspiciousConfig = suspiciousConfig
        setRecordAudioConfig(shouldEnableMicrophone)
        return fm
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        updateFeatureWithCallParams(call)
        when (call.method) {
            "start_session" -> {
                currentAsyncProcessCallback = result
                shouldEnableMicrophone = call.argument<Boolean>("enableMicrophone") ?: true
                featureManager = getFeatureManagerInstance(baseContext)
                if (featureManager != null)
                    verifyFeatureRequirementsFulfilled(
                    featureManager as FaceLivenessFeatureManager,
                    baseContext as FragmentActivity,
                    object : OnFeatureRequirementsFulfilled {
                        override fun onFeatureRequirementsFulfilledListener(prerequisitesMet: Boolean) {
                            if (prerequisitesMet) {
                    startFeature(featureManager!!)
                            } else {
                                result.error(
                                    "Feature Requirements Not Fulfilled",
                                    "Feature Requirements Not Fulfilled",
                                    null
                                )
                            }
                        }
                    }
                );
            }

            "start_ui" -> {
                currentAsyncProcessCallback = result
                shouldEnableMicrophone = call.argument<Boolean>("enableMicrophone") ?: true
                setRecordAudioConfig(shouldEnableMicrophone)

                baseContext
                baseContext.startActivityForResult(getFeatureActivity(baseContext), UI_COMP_RESULT_CODE)
            }

            "stop_session" -> coreManager.stopSession()
            "capture" -> coreManager.captureStillImage()
            "upload" -> handleUpload(call.argument("imagePath") ?: "")
            "validate" -> {
                validateLiveness(result)
            }

            else -> {
                currentAsyncProcessCallback = result
                super.onMethodCall(call, result)
            }
        }
    }

    override fun handleSessionUpdate(captureFrameUpdate: Au10Update): Map<String, Map<String, Int>> {
        val idStatus: Int = (captureFrameUpdate as FaceLivenessUpdate).statusCode
        return mapOf(FEATURE_NAME to mapOf("status" to idStatus))
    }

    override fun getFeatureName() = FEATURE_NAME

    override fun handleSessionResult(sessionResult: FeatureSessionResult) {
        val frameData: Au10Update = sessionResult.frameData
        this.sessionResult = sessionResult as FaceLivenessResult

        sendResult(
            mapOf(
                FEATURE_NAME to mapOf(
                    "status" to if (frameData.quad != null) 1 else 0,
                    "imagePath" to sessionResult.imageFile.absolutePath,
                    "croppedFilePath" to sessionResult.croppedImageFile.absolutePath
                )
            )
        )
    }

    override fun getFeatureActivity(baseContext: Activity): Intent {
        val intent = Intent(baseContext, PFLUIActivity::class.java)
        intent.putExtra("uiConfig", config)
        if (isF2F) {
            intent.putExtra("isF2F", true)
        }
        return intent
    }

    override fun updateFeatureWithCallParams(call: MethodCall) {
        config = call.argument("uiConfig") ?: ""
        isF2F = call.argument("isF2F") ?: isF2F
        suspiciousConfig = createSuspiciousConfig(call.argument("suspiciousBehaviorConfig")) ?: suspiciousConfig
    }

    private fun validateLiveness(callback: MethodChannel.Result) {
        (featureManager as FaceLivenessFeatureManager).validateLiveness(
            sessionResult,
            object : LivenessCallback {
                override fun onSuccess(result: FaceLivenessResult) {
                    callback.success(
                        mapOf(
                            FEATURE_NAME to mapOf(
                                "status" to 1,
                                "details" to "Liveness Passed",
                                "result" to mapOf(
                                    "probability" to result.probability,
                                    "quality" to result.quality,
                                    "score" to result.score
                                )
                            )
                        )
                    )
                }

                override fun onFail(result: FaceLivenessResult) {
                    callback.success(
                        mapOf(
                            FEATURE_NAME to mapOf(
                                "status" to 0,
                                "details" to "Liveness Failed",
                                "result" to mapOf(
                                    "probability" to result.probability,
                                    "quality" to result.quality,
                                    "score" to result.score
                                )
                            )
                        )
                    )
                }

                override fun onError(error: FeatureSessionError?) {
                    callback.error(
                        error?.errorCode.toString(),
                        error?.errorTitle,
                        error?.errorMessage
                    )
                }
            })
    }

    private fun verifyFeatureRequirementsFulfilled(featureManager: FaceLivenessFeatureManager,baseContext: FragmentActivity, listener: OnFeatureRequirementsFulfilled) {
        featureManager.verifyFeatureRequirementsFulfilled(
            baseContext,
            listener
        )
    }

    private fun createSuspiciousConfig(configMap: Map<String, Any?>?): SuspiciousConfig? {
        if (configMap == null) return null
        val config = SuspiciousConfig().apply {
            checkInterval =
                configMap["checkInterval"] as? Int ?: checkInterval
            stillDeviceThreshold =
                configMap["stillDeviceThreshold"] as? Float ?: stillDeviceThreshold
            preFilterThreshold =
                configMap["preFilterThreshold"] as? Float ?: preFilterThreshold
            fastFilterThreshold =
                configMap["fastFilterThreshold"] as? Float ?: fastFilterThreshold
            pixelPerfectThreshold =
                configMap["pixelPerfectThreshold"] as? Float ?: pixelPerfectThreshold
        }
        return config
    }

    fun sendResult(result: FaceLivenessResult, status: Int, details: String) {
        super.sendResult(
            mapOf(
                FEATURE_NAME to mapOf(
                    "status" to status,
                    "details" to details,
                    "result" to mapOf(
                        "probability" to result.probability,
                        "quality" to result.quality,
                        "score" to result.score
                    )
                )
            )
        )
    }

    private fun setRecordAudioConfig(enableMicrophone: Boolean) {
        try {
            val configManagerClass = Class.forName("com.au10tix.sdk.core.ConfigManager")
            val instanceField = configManagerClass.getField("INSTANCE")
            val configManagerInstance = instanceField.get(null)
            val getConfigMethod = configManagerClass.getMethod("getConfig")
            var config = getConfigMethod.invoke(configManagerInstance) as? MutableMap<String, Any>

            if (config == null) {
                config = mutableMapOf()
            }

            config.put("recordAudio", enableMicrophone)
        } catch (e: Exception) {
            Log.e("SdkPflFlutterPlugin", "Error setting recordAudio config: ${e.message}")
        }
    }

    companion object {
        private const val FEATURE_NAME = "pfl"
    }
}