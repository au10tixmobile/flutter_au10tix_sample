package com.au10tix.sdk_core_flutter

import android.content.Intent
import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity
import com.au10tix.sdk.core.Au10xCore
import com.au10tix.sdk.abstractions.FeatureManager
import com.au10tix.sdk.protocol.Au10Update
import com.au10tix.sdk.protocol.FeatureSessionError
import com.au10tix.sdk.protocol.FeatureSessionResult
import com.au10tix.sdk.ui.Au10UIManager
import com.au10tix.sdk.ui.UICallback
import com.au10tix.sdk_core_flutter.SdkBasePlugin.Companion.UI_COMP_RESULT_CODE
import org.json.JSONObject

abstract class UICompActivity : AppCompatActivity() {
    private var showPrimaryButton: Boolean = true
    private var canUpload: Boolean = true
    private var showCloseButton: Boolean = true
    private var au10UIManager: Au10UIManager? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main_fragment)
        startUIComponent()
    }

    override fun onDestroy() {
        super.onDestroy()
        Au10xCore.getInstance(null).stopSession()
        au10UIManager?.destroy()
    }

    private fun startUIComponent() {
        val featureManager = getFeatureManager()
        handleUiConfigs(featureManager)
        val builder = Au10UIManager.Builder(this, featureManager, object : UICallback() {
            override fun onSessionResult(sessionResult: FeatureSessionResult) {
                val intent = Intent()
                parseResultsToIntent(sessionResult, intent)
                setResult(UI_COMP_RESULT_CODE, intent)
                finish()
            }

            override fun onSessionError(featureSessionError: FeatureSessionError) {
                //todo:
            }

            override fun onSessionUpdate(p0: Au10Update?) {
                //todo:
            }

            override fun onFail(p0: FeatureSessionResult?) {
                //todo:
            }
        })
        builder.showPrimaryButton(showPrimaryButton)
        builder.canUpload(canUpload)
        builder.showCloseButton(showCloseButton)
        au10UIManager = builder.build()
        val fragment = au10UIManager?.generateFragment()
        if (fragment != null) {
            supportFragmentManager.beginTransaction().add(R.id.nav_host_fragment, fragment).commit()
        }
    }

    private fun handleUiConfigs(featureManager: FeatureManager?) {
        val configJson = intent.extras?.getString("uiConfig", "")
        if (!configJson.isNullOrEmpty() && configJson != "null") {
            val jsonObject = JSONObject(configJson)
            val showIntroScreen = jsonObject.getBoolean("showIntroScreen")
            addUIConfigsToFeature(featureManager!!, showIntroScreen)
            showCloseButton = jsonObject.getBoolean("showCloseButton")
            canUpload = jsonObject.getBoolean("canUpload")
            showPrimaryButton = jsonObject.getBoolean("showPrimaryButton")
        }
        addUIExtraConfigurations(featureManager!!, intent.extras)
    }

    open fun parseResultsToIntent(
        sessionResult: FeatureSessionResult,
        intent: Intent
    ) {
        if (sessionResult.imageFile != null) {
            intent.putExtra("imagePath", sessionResult.imageFile.absolutePath)
        }
        if (sessionResult.croppedImageFile != null) {
            intent.putExtra("croppedFilePath", sessionResult.croppedImageFile.absolutePath)
        }
    }

    abstract fun getFeatureManager(): FeatureManager?
    abstract fun addUIConfigsToFeature(featureManager: FeatureManager, showIntroScreen: Boolean)
    abstract fun addUIExtraConfigurations(featureManager: FeatureManager, extras: Bundle? = null)
}
