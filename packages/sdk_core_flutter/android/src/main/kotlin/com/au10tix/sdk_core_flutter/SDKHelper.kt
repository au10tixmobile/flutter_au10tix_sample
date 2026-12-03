package com.au10tix.sdk_core_flutter

import android.content.Context
import android.util.Log
import androidx.lifecycle.LifecycleOwner
import com.au10tix.sdk.abstractions.FeatureManager

open class SDKHelper {
    companion object {
        fun getFeature(featureClassName: String, baseContext: Context): FeatureManager {
            val lifecycleOwner: LifecycleOwner = baseContext as LifecycleOwner
            return createClass(
                featureClassName, arrayOf(
                    Context::class.java,
                    LifecycleOwner::class.java
                ),
                baseContext,
                lifecycleOwner
            ) as FeatureManager
        }

        private fun createClass(
            className: String,
            parameterTypes: Array<Class<*>?>,
            vararg args: Any?
        ): Any? {
            try {
                val clazz = Class.forName(className)
                val constructor = clazz.getConstructor(*parameterTypes)
                return constructor.newInstance(*args)
            } catch (e: Throwable) {
                e.message?.let { Log.e("PLUGIN", it) }
            }
            return null
        }
    }
}