package com.au10tix.sdk_sdc_flutter

import android.os.Bundle
import com.au10tix.poa.PoaFeatureManager
import com.au10tix.sdk.abstractions.FeatureManager
import com.au10tix.sdk_core_flutter.SDKHelper
import com.au10tix.sdk_core_flutter.UICompActivity

class POAUIActivity : UICompActivity() {
    override fun getFeatureManager(): FeatureManager {
        return SDKHelper.getFeature(
            SdkSdcFlutterPlugin.POA_FM, this
        ) as PoaFeatureManager
    }

    override fun addUIConfigsToFeature(featureManager: FeatureManager, showIntroScreen: Boolean) {
        val fm = featureManager as PoaFeatureManager
        fm.isShowIntroScreen = showIntroScreen
    }

    override fun addUIExtraConfigurations(featureManager: FeatureManager, extras: Bundle?) {
        //no-op
    }
}