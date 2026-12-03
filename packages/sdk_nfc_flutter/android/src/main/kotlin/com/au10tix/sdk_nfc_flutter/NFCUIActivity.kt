package com.au10tix.sdk_nfc_flutter

import android.os.Bundle
import android.util.Log
import com.au10tix.nfc.NFCFeatureManager
import com.au10tix.nfc.PassportFeatureManager
import com.au10tix.sdk.abstractions.FeatureManager
import com.au10tix.sdk_core_flutter.SDKHelper
import com.au10tix.sdk_core_flutter.UICompActivity

class NFCUIActivity : UICompActivity() {

    private var isID: Boolean = false

    override fun onCreate(savedInstanceState: Bundle?) {
        // Set theme before super.onCreate to ensure proper resource resolution
        setTheme(androidx.appcompat.R.style.Theme_AppCompat_Light_NoActionBar)
        super.onCreate(savedInstanceState)
    }

    override fun getFeatureManager(): FeatureManager {
        isID = intent.getBooleanExtra("isID", false)

        Log.d("NFCUIActivity", "getFeatureManager called - isID: $isID")

        val featureManager = try {
            if (!isID) {
                Log.d("NFCUIActivity", "Creating PassportFeatureManager")
                NFCSDKHelper.getFeature(
                    SdkNfcFlutterPlugin.PASSPORT_FM, this
                ) as? PassportFeatureManager
            } else {
                Log.d("NFCUIActivity", "Creating NFCFeatureManager")
                NFCSDKHelper.getFeature(
                    SdkNfcFlutterPlugin.NFC_FM, this
                ) as? NFCFeatureManager
            }
        } catch (e: Exception) {
            Log.e("NFCUIActivity", "Exception creating FeatureManager", e)
            null
        }

        if (featureManager == null) {
            val errorMsg = "Failed to create FeatureManager for ${if (!isID) "Passport" else "NFC"} mode"
            Log.e("NFCUIActivity", errorMsg)
            throw RuntimeException(errorMsg)
        }

        Log.d("NFCUIActivity", "Successfully created FeatureManager: ${featureManager.javaClass.simpleName}")
        return featureManager
    }

    override fun addUIConfigsToFeature(featureManager: FeatureManager, showIntroScreen: Boolean) {
        Log.d("NFCUIActivity", "addUIConfigsToFeature called - showIntroScreen: $showIntroScreen")

        // Apply UI configurations if the feature manager supports them
        try {
            when (featureManager) {
                is PassportFeatureManager -> {
                    // Configure passport-specific UI settings
                    Log.d("NFCUIActivity", "Configuring PassportFeatureManager UI")
                    // Add passport-specific configurations here if needed
                }
                is NFCFeatureManager -> {
                    // Configure NFC-specific UI settings
                    Log.d("NFCUIActivity", "Configuring NFCFeatureManager UI")
                    // Add NFC-specific configurations here if needed
                }
                else -> {
                    Log.w("NFCUIActivity", "Unknown FeatureManager type: ${featureManager.javaClass.simpleName}")
                }
            }
        } catch (e: Exception) {
            Log.e("NFCUIActivity", "Failed to configure UI for FeatureManager", e)
        }
    }

    override fun addUIExtraConfigurations(featureManager: FeatureManager, extras: Bundle?) {
        Log.d("NFCUIActivity", "addUIExtraConfigurations called with extras: $extras")

        // Apply extra configurations from Flutter if any were passed
        extras?.let { bundle ->
            try {
                // Process UI configuration from Flutter
                val uiConfig = intent.getStringExtra("uiConfig")
                if (!uiConfig.isNullOrEmpty()) {
                    Log.d("NFCUIActivity", "Applying UI config: $uiConfig")
                    // Parse and apply UI configuration if needed
                }

                // Log all extra bundle keys for debugging
                for (key in bundle.keySet()) {
                    val value = bundle.get(key)
                    Log.d("NFCUIActivity", "Extra config [$key]: $value")
                }
            } catch (e: Exception) {
                Log.e("NFCUIActivity", "Failed to apply extra configurations", e)
            }
        } ?: run {
            Log.d("NFCUIActivity", "No extra configurations provided")
        }
    }
}
