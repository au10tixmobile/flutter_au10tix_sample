package com.au10tix.sdk_core_flutter

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import java.io.File
import com.au10tix.sdk.backend.Au10Backend
import com.au10tix.sdk.backend.BackendCallback
import com.au10tix.sdk.backend.BackendCache
import com.au10tix.sdk.commons.Au10Error
import com.au10tix.sdk.core.Au10xCore
import com.au10tix.sdk.core.Au10xCore.analyzePotentialRisks
import com.au10tix.sdk.core.OnPrepareCallback
import com.au10tix.sdk.protocol.FeatureSessionError
import com.au10tix.sdk.types.EnvRisk
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel.Result
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject


class SdkCoreFlutterPlugin : FlutterPlugin, SdkBasePlugin(channelName = CHANNEL_NAME) {

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "init" -> init(call.argument("workflowData") ?: "", result)
            "destroy" -> destroy(result)
            "isPrepared" -> checkPrepared(result)
            "clearCache" -> clearCache(result)
            "send_request" -> sendWorkflowRequest(result)
            "getSessionId" -> getSessionId(result)
            "isOfflineMode" -> checkOfflineMode(result)
            "getNativeSdkVersion" -> getNativeSdkVersion(result)
            "analyzePotentialRisks" -> analyzePotentialRisks( result)
            "clearDynamicAssetsCache" -> result.success(true)
            "updatePhotoForComparison" -> updatePhotoForComparison(call, result)
            else -> result.notImplemented()
        }
    }

    private fun analyzePotentialRisks(result: Result) {
        var riskList:ArrayList<EnvRisk> = Au10xCore.analyzePotentialRisks(baseContext)
        result.success(riskList.map { risk -> risk.name.toString() })
    }

    private fun checkPrepared(result: Result) {
        result.success(Au10xCore.isPrepared())
    }

    private fun checkOfflineMode(result: Result) {
        result.success(Au10xCore.isOffline())
    }
    private fun getSessionId(result: Result) {
        result.success(Au10xCore.getSessionId())
    }
    private fun getNativeSdkVersion(result: Result) {
        result.success(Au10xCore.getSDKVersion())
    }
    private fun destroy(result: Result) {
        Au10xCore.getInstance(baseContext).destroy()
        result.success(true)
    }
    private fun clearCache(result: Result) {
        Au10xCore.clearCache(baseContext)
        result.success(true)
    }
    private fun sendWorkflowRequest(result: Result) {
        Au10Backend.sendRequest(buildCallback(result))
    }

    private fun updatePhotoForComparison(call: MethodCall, result: Result) {
        try {
            val imagePath = call.argument<String>("imagePath") ?: ""
            if (imagePath.isNotEmpty()) {
                val f2f = BitmapFactory.decodeFile(imagePath)
                if (f2f == null) {
                    result.error("BITMAP_ERROR", "Failed to decode image to Bitmap", null)
                    return
                }
                BackendCache.getInstance().setFF2(f2f);
                print("set f2f: $f2f")

                print("Image for comparison updated: $imagePath")
                result.success(
                    mapOf(
                        "beKit" to mapOf("message" to "Photo for comparison updated successfully")
                    )
                )
            } else {
                result.error("BITMAP_ERROR", "Failed to decode image to Bitmap", null)
            }

        } catch (e: Exception) {
            result.error("UPDATE_PHOTO_ERROR", "Failed to update photo for comparison", e.message)
        }
    }

    override fun updateFeatureWithCallParams(call: MethodCall) {
        //no-op
    }

    override fun getFeatureName() = FEATURE_NAME

    private fun init(authToken: String, result: Result) {
        val jsonObject = JSONObject(authToken)
        val response = JSONObject(jsonObject.getString("response"))
        val accessToken = response.getString("accessToken")
        val sessionToken = response.getString("session")
        val assets = try {
            JSONArray(response.getString("assets"))
        } catch (e: JSONException) {
            JSONArray()
        }
        Au10xCore.getInstance(baseContext).setHost("flutter")
        Au10xCore.prepare(baseContext,
            accessToken,
            sessionToken,
            assets,
            object : OnPrepareCallback {
                override fun onPrepareError(error: Au10Error) {
                    result.error("prepareError", "Failed to Prepare Session", error.message)
                }

                override fun onPrepared(sessionId: String) {
                    result.success(
                        mapOf("init" to "Session Prepared Successfully")
                    )
                }
            })
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        handleAttachToEngine(binding)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        handleDetachFromEngine()
    }

    private fun buildCallback(result: Result): BackendCallback {
        return object : BackendCallback {
            override fun onSuccess(requestID: String?) {
                result.success(
                    mapOf(
                        "beKit" to mapOf("message" to "Send request success")
                    )
                )
            }

            override fun onError(error: FeatureSessionError?) {
                result.success(
                    mapOf(
                        "beKit" to mapOf(
                            "error" to error?.message, "message" to "Send request failed"
                        )
                    )
                )
            }
        }
    }

    companion object {
        private const val CHANNEL_NAME = "com.au10tix.fluttersdk"
        private const val FEATURE_NAME = "core"
    }
}
