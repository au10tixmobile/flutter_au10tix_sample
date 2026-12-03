package com.au10tix.sdk_vc_flutter

import android.os.Bundle
import android.util.Log
import android.content.Intent
import com.au10tix.sdk.abstractions.FeatureManager
import com.au10tix.sdk_core_flutter.SDKHelper
import com.au10tix.sdk_core_flutter.UICompActivity
import com.au10tix.voiceconsent.VoiceConsentFeatureManager
import com.au10tix.voiceconsent.VoiceConsentConfig
import com.au10tix.voiceconsent.VoiceConsentResult
import com.au10tix.sdk.protocol.FeatureSessionResult

open class VCUIActivity : UICompActivity() {
    override fun getFeatureManager(): FeatureManager {
        return SDKHelper.getFeature(
            SdkVCFlutterPlugin.VC_FM, this
        ) as VoiceConsentFeatureManager
    }

    override fun addUIConfigsToFeature(featureManager: FeatureManager, showIntroScreen: Boolean) {
        val fm = featureManager as VoiceConsentFeatureManager
        fm.isShowIntroScreen = showIntroScreen
    }

    override fun addUIExtraConfigurations(featureManager: FeatureManager, extras: Bundle?) {
        if (extras != null) {
            val fm = featureManager as VoiceConsentFeatureManager
            fm.setConfig(VoiceConsentConfig(
                extras.getString("consentText", ""),
                extras.getDouble("vcSessionTime", 20.0).toInt()
            ))
        }
    }

    override fun parseResultsToIntent(sessionResult: FeatureSessionResult, intent: Intent) {
        intent.putExtra("videoPath", (sessionResult as VoiceConsentResult).uri)
    }
}
