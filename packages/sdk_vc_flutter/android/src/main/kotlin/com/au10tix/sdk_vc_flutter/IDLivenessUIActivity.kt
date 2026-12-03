package com.au10tix.sdk_vc_flutter

import android.os.Bundle
import android.util.Log
import android.content.Intent
import com.au10tix.sdk.abstractions.FeatureManager
import com.au10tix.sdk_core_flutter.SDKHelper
import com.au10tix.sdk_core_flutter.UICompActivity
import com.au10tix.sdk.protocol.FeatureSessionResult
import com.au10tix.voiceconsent.IDLivenessFeatureManager
import com.au10tix.voiceconsent.IDLivenessConfig
import com.au10tix.voiceconsent.VoiceConsentResult
import kotlin.Int

open class IDLivenessUIActivity : UICompActivity() {
    override fun getFeatureManager(): FeatureManager {
        return SDKHelper.getFeature(
            SdkVCFlutterPlugin.ID_FM, this
        ) as IDLivenessFeatureManager
    }

    override fun addUIConfigsToFeature(featureManager: FeatureManager, showIntroScreen: Boolean) {
        val fm = featureManager as IDLivenessFeatureManager
        fm.isShowIntroScreen = showIntroScreen
    }

    override fun addUIExtraConfigurations(featureManager: FeatureManager, extras: Bundle?) {
        if (extras != null) {
            val fm = featureManager as IDLivenessFeatureManager

            val showConsent = extras.getBoolean("showConsent", true)
            val frontDuration = extras.getDouble("frontDuration", IDLivenessConfig.DEFAULT_SIDE_TIME.toDouble()).toInt()
            val backDuration = extras.getDouble("backDuration", IDLivenessConfig.DEFAULT_SIDE_TIME.toDouble()).toInt()
            val tiltedDuration = extras.getDouble("tiltedDuration", IDLivenessConfig.DEFAULT_SIDE_TIME.toDouble()).toInt()
            val instructionsDuration = extras.getDouble("instructionsDuration", IDLivenessConfig.DEFAULT_BREAK_TIME.toDouble()).toInt()

            fm.setConfig(IDLivenessConfig(
                instructionsDuration,
                frontDuration,
                tiltedDuration,
                backDuration,
                showConsent
            ))
        }
    }

    override fun parseResultsToIntent(sessionResult: FeatureSessionResult, intent: Intent) {
        intent.putExtra("videoPath", (sessionResult as VoiceConsentResult).uri)
    }
}
