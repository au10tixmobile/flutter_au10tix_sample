package com.au10tix.sdk_nfc_flutter

import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import com.au10tix.sdk.abstractions.FeatureManager
import com.au10tix.sdk.commons.ImageRepresentation
import com.au10tix.sdk.protocol.Au10Update
import com.au10tix.sdk.protocol.FeatureSessionResult
import com.au10tix.sdk_core_flutter.SDKHelper
import com.au10tix.sdk_core_flutter.SdkBasePlugin
import android.app.Activity
import android.content.Intent
import com.au10tix.nfc.NFCFeatureManager
import com.au10tix.nfc.PassportFeatureManager
import com.au10tix.nfc.session.Au10NFCUpdate
import com.au10tix.nfc.session.NFCSessionResult
import android.util.Log

/** SdkNfcFlutterPlugin */
class SdkNfcFlutterPlugin :
    FlutterPlugin, SdkBasePlugin(
    cameraViewType = "au10tixCameraViewNFC",
    channelName = "sdk_nfc_flutter",
    streamName = "sdk_nfc_flutter/stream"
) {
    private var isID: Boolean = false
    private var config: String? = null

    override fun onMethodCall(call: MethodCall, result: Result) {
        Log.d(TAG, "onMethodCall: ${call.method}")

        when (call.method) {
            "resume_nfc_scan" -> {
                Log.d(TAG, "resume_nfc_scan called")
                // Wrap result for this specific call
                val wrappedResult = SafeMethodChannelResult(result)
                resumeNfcScan(wrappedResult)
            }
            "stop_session" -> {
                Log.d(TAG, "stop_session called - performing explicit session termination")
                // Wrap result for this specific call
                val wrappedResult = SafeMethodChannelResult(result)
                stopSession(wrappedResult)
            }
            "getStatusText" -> {
                // This is a synchronous call - use result directly
                val statusCode = call.argument<Int>("status")
                if (statusCode != null) {
                    val statusText = NfcStatusMapper.getStatusText(statusCode)
                    result.success(statusText)
                } else {
                    result.error("INVALID_ARGUMENT", "Status code is required", null)
                }
            }
            else -> {
                Log.d(TAG, "Delegating method ${call.method} to base class")
                // Wrap the result for async session calls
                val wrappedResult = SafeMethodChannelResult(result)
                currentAsyncProcessCallback = wrappedResult
                // CRITICAL: Pass the wrapped safeResult to base class, NOT the original result
                // This ensures the base class error handlers use our safe wrapper
                super.onMethodCall(call, wrappedResult)
            }
        }
    }

    override fun getFeatureName() = if (!isID) FEATURE_NAME_PASSPORT else FEATURE_NAME_NFC

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: android.content.Intent?): Boolean {
        Log.d(TAG, "onActivityResult - requestCode: $requestCode, resultCode: $resultCode")

        if (resultCode == Activity.RESULT_CANCELED) {
            Log.d(TAG, "Activity result: RESULT_CANCELED - User cancelled the session")
            val cancelResult = mapOf(
                getFeatureName() to mapOf(
                    "status" to 201,
                    "message" to "User aborted session",
                    "cancelled" to true
                )
            )
            logAndSendResult(cancelResult)
            return true
        }

        return super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        Log.d(TAG, "onAttachedToEngine - Attaching NFC Flutter plugin to engine")
        handleAttachToEngine(flutterPluginBinding)
        Log.d(TAG, "NFC Flutter plugin attached successfully")
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        Log.d(TAG, "onDetachedFromEngine - Detaching NFC Flutter plugin from engine")

        try {
            Log.d(TAG, "Stopping any active session during cleanup")
            if (featureManager != null) {
                Log.d(TAG, "Cleaning up feature manager: ${featureManager!!.javaClass.simpleName}")
            }
        } catch (e: Exception) {
            Log.e(TAG, "Exception during plugin cleanup", e)
        }

        handleDetachFromEngine()
        Log.d(TAG, "NFC Flutter plugin detached successfully")
    }

    override fun updateFeatureWithCallParams(call: MethodCall) {
        config = call.argument("uiConfig") ?: ""
        isID = call.argument("isID") ?: true
        Log.d(TAG, "updateFeatureWithCallParams - isID: $isID, config: $config")
    }

    override fun getFeatureManagerInstance(baseContext: Activity): FeatureManager {
        val featureName = if (!isID) PASSPORT_FM else NFC_FM
        Log.d(TAG, "getFeatureManagerInstance - Creating feature manager: $featureName")

        return try {
            val manager = if (!isID) {
                createPassportFeatureManager(baseContext)
            } else {
                createNFCFeatureManager(baseContext)
            }
            Log.d(TAG, "Feature manager created successfully: ${manager.javaClass.simpleName}")
            manager
        } catch (e: Exception) {
            Log.e(TAG, "Failed to create FeatureManager", e)
            throw RuntimeException("Failed to create ${if (!isID) "Passport" else "NFC"} FeatureManager", e)
        }
    }

    private fun createPassportFeatureManager(baseContext: Activity): PassportFeatureManager {
        val manager = NFCSDKHelper.getFeature(PASSPORT_FM, baseContext)
        return when {
            manager == null -> throw IllegalStateException("NFCSDKHelper returned null for PassportFeatureManager")
            manager is PassportFeatureManager -> manager
            else -> throw ClassCastException("Expected PassportFeatureManager, got ${manager.javaClass.simpleName}")
        }
    }

    private fun createNFCFeatureManager(baseContext: Activity): NFCFeatureManager {
        val manager = NFCSDKHelper.getFeature(NFC_FM, baseContext)
        return when {
            manager == null -> throw IllegalStateException("NFCSDKHelper returned null for NFCFeatureManager")
            manager is NFCFeatureManager -> manager
            else -> throw ClassCastException("Expected NFCFeatureManager, got ${manager.javaClass.simpleName}")
        }
    }

    override fun getFeatureActivity(baseContext: Activity): Intent {
        Log.d(TAG, "getFeatureActivity - Starting NFCUIActivity with isID: $isID")
        val intent = Intent(baseContext, NFCUIActivity::class.java)
        intent.putExtra("uiConfig", config)
        intent.putExtra("isID", isID)
        return intent
    }

    override fun handleSessionResult(sessionResult: FeatureSessionResult) {
        Log.d(TAG, "handleSessionResult - Result type: ${sessionResult.javaClass.simpleName}")

        try {
            if (sessionResult is NFCSessionResult) {
                Log.d(TAG, "NFCSessionResult - isNfcScanned: ${sessionResult.isNfcScanned()}")

                // Check if NFC scan is complete
                if (!sessionResult.isNfcScanned()) {
                    Log.d(TAG, "NFC scan not complete, attempting to resume NFC scan...")
                    val passportManager = featureManager as? PassportFeatureManager
                    if (passportManager?.resumeNfcScan() != true) {
                        Log.e(TAG, "Cannot resume NFC session")
                        // Send error through result
                        sendErrorResult("Cannot resume NFC session")
                    } else {
                        Log.d(TAG, "NFC scan resumed successfully, waiting for completion...")
                    }
                    return
                }

                // NFC scanning is complete, build result
                Log.d(TAG, "NFC scan completed successfully, building final result")
                val resultMap = mutableMapOf<String, Any>(
                    "status" to 1,
                    "nfcScanned" to true,
                    "message" to "NFC scan completed successfully"
                )

                sessionResult.imageFile?.let { resultMap["imagePath"] = it.absolutePath }
                sessionResult.croppedImageFile?.let { resultMap["croppedFilePath"] = it.absolutePath }
                sessionResult.getDataByKey("bacKey")?.let { resultMap["bacKey"] = it }
                sessionResult.getDataByKey("mrzData")?.let { resultMap["mrzData"] = it }
                sessionResult.getDataByKey("documentNumber")?.let { resultMap["documentNumber"] = it }
                sessionResult.getDataByKey("personalData")?.let { resultMap["personalData"] = it }

                val finalResult = mapOf(getFeatureName() to resultMap)
                Log.d(TAG, "Sending final result: $finalResult")
                logAndSendResult(finalResult)
            } else {
                // Handle non-NFC session results
                val resultMap = mutableMapOf<String, Any>(
                    "status" to 1,
                    "message" to "Session completed successfully"
                )
                sessionResult.imageFile?.let { resultMap["imagePath"] = it.absolutePath }
                sessionResult.croppedImageFile?.let { resultMap["croppedFilePath"] = it.absolutePath }

                logAndSendResult(mapOf(getFeatureName() to resultMap))
            }
        } catch (e: Exception) {
            Log.e(TAG, "Exception in handleSessionResult: ${e.message}", e)
            // Send error through result instead of silent failure
            sendErrorResult(getErrorMessage(e))
        }
    }

    private fun sendErrorResult(errorMessage: String) {
        Log.e(TAG, "Sending error result: $errorMessage")
        val errorResult = mapOf(
            getFeatureName() to mapOf(
                "status" to 0,
                "error" to true,
                "errorMessage" to errorMessage,
                "message" to errorMessage
            )
        )
        logAndSendResult(errorResult)
    }

    private fun getErrorMessage(error: Throwable): String {
        print(error.toString())
        val errorString = error.toString()
        return error.message ?: "NFC scan failed.\n\nPlease try again or contact support."
    }

    override fun handleSessionUpdate(captureFrameUpdate: Au10Update): Map<String, Map<String, Int>>? {
        if (captureFrameUpdate is Au10NFCUpdate) {
            val status = captureFrameUpdate.getCurrentStatus()

            // Use centralized status mapper to get status information
            val statusInfo = NfcStatusMapper.getStatusInfo(status)

            Log.d(TAG, "NFC Progress: ${statusInfo.progress}% - ${statusInfo.statusText}")

            return mapOf(
                getFeatureName() to mapOf(
                    "status" to status,
                    "progress" to statusInfo.progress,
                    "timestamp" to System.currentTimeMillis().toInt()
                )
            )
        }
        return null
    }

    private fun logAndSendResult(result: Map<String, Any>) {
        Log.d(TAG, "logAndSendResult called with: $result")
    }

    private fun resumeNfcScan(result: MethodChannel.Result) {
        Log.d(TAG, "resumeNfcScan - Attempting to resume NFC scan")
        try {
            val passportManager = featureManager as? PassportFeatureManager
            if (passportManager != null) {
                val success = passportManager.resumeNfcScan()
                Log.d(TAG, "Resume NFC scan result: $success")

                result.success(
                    mapOf(
                        getFeatureName() to mapOf(
                            "status" to 200,
                            "message" to if (success) "NFC scan resumed successfully" else "NFC scan resume attempted"
                        )
                    )
                )
            } else {
                result.error(
                    "INVALID_FEATURE_MANAGER",
                    "Feature manager is not a PassportFeatureManager",
                    null
                )
            }
        } catch (e: Exception) {
            Log.e(TAG, "Exception during NFC scan resume", e)
            result.error("NFC_RESUME_EXCEPTION", "Exception during NFC resume: ${e.message}", null)
        }
    }

    private fun stopSession(result: MethodChannel.Result) {
        Log.d(TAG, "stopSession - Performing explicit session termination")
        try {
            handleDetachFromEngine()
            result.success(
                mapOf(getFeatureName() to mapOf("status" to 200, "message" to "Session stopped successfully"))
            )
        } catch (e: Exception) {
            Log.e(TAG, "Exception during session stop", e)
            result.error("SESSION_STOP_EXCEPTION", "Exception during session stop: ${e.message}", null)
        }
    }

    companion object {
        private const val TAG = "SdkNfcFlutterPlugin"
        private const val FEATURE_NAME_PASSPORT = "passport"
        private const val FEATURE_NAME_NFC = "nfc"
        const val NFC_FM = "com.au10tix.nfc.NFCFeatureManager"
        const val PASSPORT_FM = "com.au10tix.nfc.PassportFeatureManager"
    }
}

