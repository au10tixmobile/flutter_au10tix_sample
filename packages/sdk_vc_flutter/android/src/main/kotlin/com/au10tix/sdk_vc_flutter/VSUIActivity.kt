package com.au10tix.sdk_vc_flutter

import android.os.Bundle
import android.util.Log
import android.content.Intent
import com.au10tix.sdk.abstractions.FeatureManager
import com.au10tix.sdk_core_flutter.SDKHelper
import com.au10tix.sdk_core_flutter.UICompActivity
import com.au10tix.sdk.protocol.FeatureSessionResult
import com.au10tix.voiceconsent.VideoSessionFeatureManager
import com.au10tix.voiceconsent.VideoSessionConfig
import com.au10tix.voiceconsent.VoiceConsentResult

open class VSUIActivity : UICompActivity() {
    override fun getFeatureManager(): FeatureManager {
        return SDKHelper.getFeature(
            SdkVCFlutterPlugin.VS_FM, this
        ) as VideoSessionFeatureManager
    }

    override fun addUIConfigsToFeature(featureManager: FeatureManager, showIntroScreen: Boolean) {
        val fm = featureManager as VideoSessionFeatureManager
        fm.isShowIntroScreen = showIntroScreen
    }

    override fun addUIExtraConfigurations(featureManager: FeatureManager, extras: Bundle?) {
        if (extras != null) {
            val fm = featureManager as VideoSessionFeatureManager

            fm.setConfig(VideoSessionConfig(
                extras.getString("consentText", ""),
                extras.getDouble("selfieDuration", -1.0).toInt(),
                extras.getDouble("idDuration", -1.0).toInt(),
                true
            ))
        }
    }

    override fun parseResultsToIntent(sessionResult: FeatureSessionResult, intent: Intent) {
        intent.putExtra("videoPath", (sessionResult as VoiceConsentResult).uri)
    }
}
