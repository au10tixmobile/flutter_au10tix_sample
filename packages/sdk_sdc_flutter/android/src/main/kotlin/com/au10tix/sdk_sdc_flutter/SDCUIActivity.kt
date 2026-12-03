package com.au10tix.sdk_sdc_flutter

import android.os.Bundle
import android.util.Log
import com.au10tix.sdk.abstractions.FeatureManager
import com.au10tix.sdk_core_flutter.SDKHelper
import com.au10tix.sdk_core_flutter.UICompActivity
import com.au10tix.smartDocument.SmartDocumentFeatureManager

open class SDCUIActivity : UICompActivity() {
    override fun getFeatureManager(): FeatureManager {
        return SDKHelper.getFeature(
            SdkSdcFlutterPlugin.SDC_FM, this
        ) as SmartDocumentFeatureManager
    }

    override fun addUIConfigsToFeature(featureManager: FeatureManager, showIntroScreen: Boolean) {
        val fm = featureManager as SmartDocumentFeatureManager
        fm.isShowIntroScreen = showIntroScreen
    }

    override fun addUIExtraConfigurations(featureManager: FeatureManager, extras: Bundle?) {
        if (extras != null) {
            val fm = featureManager as SmartDocumentFeatureManager
            fm.isFrontSide = extras.getBoolean("isFrontSide", true)
        }
    }
}