package com.au10tix.sdk_pfl_flutter_example

import android.app.Activity
import android.media.projection.MediaProjectionManager
import android.os.Bundle
import android.widget.Toast
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.plugin.common.MethodChannel
import io.flutter.embedding.engine.FlutterEngine

class MainActivity: FlutterFragmentActivity() {
    private val mediaProjectionManager: MediaProjectionManager by lazy {
        getSystemService(MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
    }

    private var pendingResult: MethodChannel.Result? = null

    private val resultLauncher = registerForActivityResult(ActivityResultContracts.StartActivityForResult()) { result ->
        if (result.resultCode == Activity.RESULT_OK) {
            // Permission granted
            val intent = result.data
//            savePermissionGranted() // Only for tracking purposes
            Toast.makeText(this, "Screen recording permission granted", Toast.LENGTH_SHORT).show()
            pendingResult?.success(true)
        } else {
            // Permission denied
            Toast.makeText(this, "Screen recording permission denied", Toast.LENGTH_SHORT).show()
            pendingResult?.success(false)
        }
        pendingResult = null  // Clear reference to avoid memory leaks
    }

    private val CHANNEL = "com.au10tix.sdk_pfl_flutter/permission"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "checkPermission") {

                checkScreenRecordingPermission(result)
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
    }

    private fun checkScreenRecordingPermission(result: MethodChannel.Result) {
        // Always request permission for screen recording
        // Don't check SharedPreferences since screen recording permission
        // must be granted each time
        pendingResult = result
        requestScreenRecordingPermission()
    }




    private fun checkIfPermissionGranted(): Boolean {
        // Screen recording permissions aren't persistent across app sessions
        // We can track if the user has previously granted permission using SharedPreferences
        val sharedPreferences = getSharedPreferences("screen_recording_prefs", MODE_PRIVATE)
        val hasGrantedBefore = sharedPreferences.getBoolean("has_granted_permission", false)

        // Even if granted before, we'll still need to request permission again
        // This is just to potentially show different UI flows for first-time vs repeat users
        return hasGrantedBefore
    }

//    private fun savePermissionGranted() {
//        getSharedPreferences("screen_recording_prefs", MODE_PRIVATE)
//            .edit()
//            .putBoolean("has_granted_permission", true)
//            .apply()
//    }

    private fun requestScreenRecordingPermission() {
        val permissionIntent = mediaProjectionManager.createScreenCaptureIntent()
        resultLauncher.launch(permissionIntent)
    }
}