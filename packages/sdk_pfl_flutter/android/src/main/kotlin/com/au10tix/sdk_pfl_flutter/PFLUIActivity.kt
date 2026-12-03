package com.au10tix.sdk_pfl_flutter

import android.os.Bundle
import com.au10tix.faceliveness.FaceLivenessFeatureManager
import com.au10tix.sdk.abstractions.FeatureManager
import com.au10tix.sdk_core_flutter.SDKHelper
import com.au10tix.sdk_core_flutter.UICompActivity

class PFLUIActivity : UICompActivity() {
    override fun getFeatureManager(): FeatureManager? {
        return SDKHelper.getFeature(
            "com.au10tix.faceliveness.FaceLivenessFeatureManager",
            this
        ) as FaceLivenessFeatureManager?
    }

    override fun addUIConfigsToFeature(featureManager: FeatureManager, showIntroScreen: Boolean) {
        val fm = featureManager as FaceLivenessFeatureManager
        fm.isShowIntroScreen = showIntroScreen
    }

    override fun addUIExtraConfigurations(featureManager: FeatureManager, extras: Bundle?) {
        if (extras != null) {
            val fm = featureManager as FaceLivenessFeatureManager
            fm.isF2F = extras.getBoolean("isF2F", false)
        }
    }
}