package com.au10tix.sdk_nfc_flutter

import android.app.Activity
import android.content.Context
import android.util.Log
import androidx.lifecycle.LifecycleOwner
import com.au10tix.nfc.NFCFeatureManager
import com.au10tix.nfc.PassportFeatureManager
import com.au10tix.sdk.abstractions.FeatureManager
//import com.au10tix.sdk.log.Logger
import com.au10tix.sdk_core_flutter.SDKHelper

class NFCSDKHelper : SDKHelper() {
    
    companion object {
        private const val TAG = "NFCSDKHelper"

        /**
         * Enhanced getFeature method that handles NFC-specific feature managers
         * with their unique constructor signatures
         */
        fun getFeature(featureClassName: String, baseContext: Context): FeatureManager? {
            Log.d(TAG, "getFeature called with className: $featureClassName, context: ${baseContext.javaClass.simpleName}")

            if (baseContext !is Activity) {
                Log.e(TAG, "baseContext must be an Activity for NFC feature managers")
                return null
            }

            if (baseContext !is LifecycleOwner) {
                Log.e(TAG, "baseContext must implement LifecycleOwner for NFC feature managers")
                return null
            }

            return when (featureClassName) {
                SdkNfcFlutterPlugin.PASSPORT_FM -> {
                    Log.d(TAG, "Creating PassportFeatureManager")
                    createPassportFeatureManager(baseContext, baseContext)
                }
                SdkNfcFlutterPlugin.NFC_FM -> {
                    Log.d(TAG, "Creating NFCFeatureManager")
                    createNFCFeatureManager(baseContext, baseContext)
                }
                else -> {
                    Log.w(TAG, "Unknown feature class: $featureClassName, falling back to SDKHelper")
                    // Fall back to standard SDKHelper for other feature managers
                    SDKHelper.getFeature(featureClassName, baseContext)
                }
            }
        }
        
        /**
         * Create PassportFeatureManager with proper Activity parameter
         */
        private fun createPassportFeatureManager(
            activity: Activity, 
            lifecycleOwner: LifecycleOwner
        ): PassportFeatureManager? {
            return try {
                Log.d(TAG, "Attempting to create PassportFeatureManager")
                val manager = PassportFeatureManager(activity, lifecycleOwner)
                Log.d(TAG, "Successfully created PassportFeatureManager: ${manager.javaClass.simpleName}")
                manager
            } catch (e: Exception) {
                Log.e(TAG, "Failed to create PassportFeatureManager", e)
                null
            }
        }
        
        /**
         * Create NFCFeatureManager with proper Activity parameter
         */
        private fun createNFCFeatureManager(
            activity: Activity, 
            lifecycleOwner: LifecycleOwner
        ): NFCFeatureManager? {
            return try {
                Log.d(TAG, "Attempting to create NFCFeatureManager")
                val manager = NFCFeatureManager(activity, lifecycleOwner)
                Log.d(TAG, "Successfully created NFCFeatureManager: ${manager.javaClass.simpleName}")
                manager
            } catch (e: Exception) {
                Log.e(TAG, "Failed to create NFCFeatureManager", e)
                // Try fallback approach with reflection
                tryReflectionBasedCreation(SdkNfcFlutterPlugin.NFC_FM, activity, lifecycleOwner)
            } as NFCFeatureManager?
        }
        
        /**
         * Fallback method using reflection for feature manager creation
         */
        private fun tryReflectionBasedCreation(
            className: String,
            activity: Activity,
            lifecycleOwner: LifecycleOwner
        ): FeatureManager? {
            return try {
                Log.d(TAG, "Attempting reflection-based creation for: $className")
                val clazz = Class.forName(className)
                
                // Try Activity, LifecycleOwner constructor first
                try {
                    val constructor = clazz.getConstructor(Activity::class.java, LifecycleOwner::class.java)
                    val instance = constructor.newInstance(activity, lifecycleOwner) as FeatureManager
                    Log.d(TAG, "Successfully created via reflection: ${instance.javaClass.simpleName}")
                    return instance
                } catch (e: NoSuchMethodException) {
                    Log.w(TAG, "Activity,LifecycleOwner constructor not found, trying Context,LifecycleOwner")

                    // Try Context, LifecycleOwner constructor as fallback
                    val constructor = clazz.getConstructor(Context::class.java, LifecycleOwner::class.java)
                    val instance = constructor.newInstance(activity as Context, lifecycleOwner) as FeatureManager
                    Log.d(TAG, "Successfully created via reflection with Context: ${instance.javaClass.simpleName}")
                    return instance
                }
            } catch (e: Exception) {
                Log.e(TAG, "Reflection-based creation failed for: $className", e)
                null
            }
        }
    }
}
