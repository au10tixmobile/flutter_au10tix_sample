package com.au10tix.sdk_sdc_flutter

import android.app.Activity
import android.content.Intent
import android.util.Log
import com.au10tix.poa.PoaFeatureManager
import com.au10tix.sdk.abstractions.FeatureManager
import com.au10tix.sdk.commons.ImageRepresentation
import com.au10tix.sdk.protocol.Au10Update
import com.au10tix.sdk.protocol.FeatureSessionResult
import com.au10tix.sdk_core_flutter.SDKHelper
import com.au10tix.sdk_core_flutter.SdkBasePlugin
import com.au10tix.smartDocument.FECCallback
import com.au10tix.smartDocument.FECResult
import com.au10tix.smartDocument.SmartDocumentFeatureManager
import com.au10tix.smartDocument.SmartDocumentFeatureSessionFrame
import com.au10tix.localinfer.utils.LocalSdcManager
import com.au10tix.localinfer.utils.LocalSdcManager.OperationStatus
import com.au10tix.sdk.protocol.FeatureSessionError
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import android.content.Context
import com.au10tix.sdk.security.config.SuspiciousConfig

class SdkSdcFlutterPlugin : FlutterPlugin, SdkBasePlugin(
    cameraViewType = "au10tixCameraViewSDC",
    channelName = "sdk_sdc_flutter",
    streamName = "sdk_sdc_flutter/stream"
) {

    private lateinit var applicationContext: Context
    private var isPOA: Boolean = false
    private var isFrontSide: Boolean = true
    private var config: String? = null
    private var suspiciousConfig: SuspiciousConfig? = SuspiciousConfig()
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "fec" -> handleFECRequest((call.argument("imagePath") ?: ""), result)
            "delete_models" -> deleteLocalSdcFiles(result)
            "warmup_classification_manager" -> warmupLocalSdcManager(result)
            "download_models" -> downloadLocalSdcFiles(result)
            "are_models_downloaded" -> checkLocalSdcFilesExist(result)
            "models_action_state" -> {}
            "models_availability_status" -> checkLatestLocalSdcFilesAvailable(result)
            "with_additional_feedback" -> {
                LocalSdcManager.withAdditionalFeedback = call.argument("uiConfig") ?: true
            }
            else -> {
                currentAsyncProcessCallback = result
                super.onMethodCall(call, result)
            }
        }
    }

    private fun warmupLocalSdcManager(result: MethodChannel.Result) {
        Log.d("LocalSdcManager", "Starting initialization")
        LocalSdcManager.initialize(applicationContext) { operationSuccessful, _ ->
            Log.d("LocalSdcManager", "Initialization completed with success: $operationSuccessful")
            if (!operationSuccessful) {
                Log.e("LocalSdcManager", "Initialization failed during warmup")
                result.error(
                    "InitializationError", "Initialization failed", null
                )
            } else {
                LocalSdcManager.warmup(applicationContext, object : OperationStatus {
                    override fun completedSuccessfully(
                        operationSuccessful: Boolean, err: FeatureSessionError?
                    ) {
                        if (operationSuccessful) {
                            Log.d("LocalSdcManager", "Warmup successful")
                            result.success(mapOf("status" to "warmed_up"))
                        } else {
                            Log.e("LocalSdcManager", "Warmup failed: ${err?.message}")
                            result.error(
                                "WarmupError", err?.description ?: "Unknown error", err?.message
                            )
                        }
                    }
                })
            }
        }
    }

    private fun downloadLocalSdcFiles(result: MethodChannel.Result) {
        LocalSdcManager.downloadLocalSdcFiles(applicationContext, object : OperationStatus {
            override fun completedSuccessfully(
                operationSuccessful: Boolean, err: FeatureSessionError?
            ) {
                if (operationSuccessful) {
                    Log.d("LocalSdcManager", "Download successful")
                    result.success(mapOf("status" to "downloaded"))
                } else {
                    Log.e("LocalSdcManager", "Download failed: ${err?.message}")
                    result.error(
                        "DownloadError", err?.description ?: "Unknown error", err?.message
                    )
                }
            }
        })
    }

    private fun deleteLocalSdcFiles(result: MethodChannel.Result) {
        val deleted = LocalSdcManager.deleteLocalSdcFiles(applicationContext)
        if (deleted) {
            Log.d("LocalSdcManager", "Files deleted successfully")
            result.success(mapOf("status" to "deleted"))
        } else {
            Log.e("LocalSdcManager", "Failed to delete files")
            result.error(
                "DeleteError", "Failed to delete local SDC files", null
            )
        }
    }

    private fun checkLatestLocalSdcFilesAvailable(result: MethodChannel.Result) {
        LocalSdcManager.latestLocalSdcFilesAvailable(applicationContext, object : OperationStatus {
            override fun completedSuccessfully(
                operationSuccessful: Boolean, err: FeatureSessionError?
            ) {
                if (err != null) {
                    result.error(
                        "CheckError", err.description ?: "Unknown error", err.message
                    )
                } else {
                    result.success(
                        mapOf("latestAvailable" to operationSuccessful)
                    )
                }
            }
        })
    }

    private fun checkLocalSdcFilesExist(result: MethodChannel.Result) {
        val filesExist = LocalSdcManager.localSdcFilesExist(applicationContext)
        result.success(mapOf("filesExist" to filesExist))
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = binding.applicationContext
        handleAttachToEngine(binding)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        handleDetachFromEngine()
    }

    override fun getFeatureActivity(baseContext: Activity): Intent {
        val intent = if (isPOA) Intent(baseContext, POAUIActivity::class.java) else Intent(
            baseContext, SDCUIActivity::class.java
        )
        intent.putExtra("uiConfig", config)
        if (!isFrontSide) {
            intent.putExtra("isFrontSide", false)
        }
        return intent
    }

    override fun getFeatureName() = if (isPOA) FEATURE_NAME_POA else FEATURE_NAME
    override fun updateFeatureWithCallParams(call: MethodCall) {
        config = call.argument("uiConfig") ?: ""
        isPOA = call.argument("isPOA") ?: isPOA
        isFrontSide = call.argument("isFrontSide") ?: isFrontSide
        LocalSdcManager.useLocally = call.argument("localClassification") ?: false;
        suspiciousConfig = createSuspiciousConfig(call.argument("suspiciousBehaviorConfig")) ?: suspiciousConfig
    }

    override fun getFeatureManagerInstance(baseContext: Activity): FeatureManager {
        if (isPOA) {
            return SDKHelper.getFeature(
                POA_FM, baseContext
            ) as PoaFeatureManager
        } else {
            val fm = SDKHelper.getFeature(
                SDC_FM, baseContext
            ) as SmartDocumentFeatureManager
            fm.isFrontSide = isFrontSide
            fm.suspiciousConfig = suspiciousConfig
            return fm
        }
    }

    override fun handleSessionResult(sessionResult: FeatureSessionResult) {
        val frameData: Au10Update = sessionResult.frameData
        val frame: SmartDocumentFeatureSessionFrame?
        if (frameData is SmartDocumentFeatureSessionFrame) {
            frame = frameData
            sendResult(
                mapOf(
                    getFeatureName() to mapOf(
                        "status" to frame.idStatus,
                        "imagePath" to sessionResult.imageFile.absolutePath,
                        "croppedFilePath" to sessionResult.croppedImageFile.absolutePath
                    )
                )
            )
        } else {
            //todo:
        }
    }

    override fun handleSessionUpdate(captureFrameUpdate: Au10Update): Map<String, Map<String, Int>>? {
        return if ((captureFrameUpdate as SmartDocumentFeatureSessionFrame).hasResult()) {
            val idStatus: Int = captureFrameUpdate.idStatus
            mapOf(getFeatureName() to mapOf("status" to idStatus))
        } else {
            null
        }
    }

    private fun handleFECRequest(imagePath: String, result: MethodChannel.Result) {
        SmartDocumentFeatureManager.getClassification(
            ImageRepresentation(imagePath),
            object : FECCallback {
                override fun onError(errorCode: Int, description: String?) {
                    Log.d("FEC", "error")
                    result.error("FECError"
                        , errorCode.toString(), description
                    )
                }

                override fun onResult(fecResult: FECResult) {
                    Log.d("FEC", "onResult")
                    result.success(
                        mapOf(
                            "fec" to mapOf(
                                "classificationResult" to fecResult.classificationResult,
                                // uncomment when ready in iOS
//                                "isIdBlocked" to fecResult.isIdBlocked,
//                                "is2ndSideMandatory" to fecResult.is2ndSideMandatory
                            )
                        )
                    )

                }

            })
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

    companion object {
        private const val FEATURE_NAME = "sdc"
        private const val FEATURE_NAME_POA = "poa"
        const val POA_FM = "com.au10tix.poa.PoaFeatureManager"
        const val SDC_FM = "com.au10tix.smartDocument.SmartDocumentFeatureManager"
    }
}