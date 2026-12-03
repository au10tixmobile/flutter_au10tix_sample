package com.au10tix.sdk_nfc_flutter

import android.util.Log
import io.flutter.plugin.common.MethodChannel

/**
 * Enhanced wrapper for MethodChannel.Result that prevents "Reply already submitted" crashes
 * This version uses synchronization to handle concurrent access from multiple threads
 *
 * Thread-safe implementation:
 * - Uses @Volatile for hasReplied flag to ensure visibility across threads
 * - Synchronized lock to prevent race conditions
 * - Prevents duplicate responses from causing crashes
 */
class SafeMethodChannelResult(private val result: MethodChannel.Result) : MethodChannel.Result {
    @Volatile
    private var hasReplied = false
    private val TAG = "SafeMethodChannelResult"
    private val lock = Any()

    companion object {
        // Set to true for development, false for production to reduce log verbosity
        private const val VERBOSE_LOGGING = false
    }

    override fun success(result: Any?) {
        synchronized(lock) {
            if (hasReplied) {
                Log.w(TAG, "Attempted to send success after reply already submitted - ignoring")
                if (VERBOSE_LOGGING) {
                    Log.w(TAG, "Success payload: $result")
                    Log.w(TAG, "Stack trace:", Exception("Duplicate success call"))
                }
                return
            }
            try {
                this.result.success(result)
                hasReplied = true
                if (VERBOSE_LOGGING) {
                    Log.d(TAG, "Successfully sent success response")
                }
            } catch (e: IllegalStateException) {
                if (e.message?.contains("Reply already submitted") == true) {
                    Log.e(TAG, "Caught 'Reply already submitted' in success() - response was already sent")
                    if (VERBOSE_LOGGING) {
                        Log.e(TAG, "This indicates a race condition or duplicate callback", e)
                    }
                    hasReplied = true
                } else {
                    throw e
                }
            }
        }
    }

    override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
        synchronized(lock) {
            if (hasReplied) {
                Log.w(TAG, "Attempted to send error after reply already submitted - ignoring")
                if (VERBOSE_LOGGING) {
                    Log.w(TAG, "Error code: $errorCode, message: $errorMessage, details: $errorDetails")
                    Log.w(TAG, "Stack trace:", Exception("Duplicate error call"))
                }
                return
            }
            try {
                this.result.error(errorCode, errorMessage, errorDetails)
                hasReplied = true
                if (VERBOSE_LOGGING) {
                    Log.d(TAG, "Successfully sent error response: $errorCode")
                }
            } catch (e: IllegalStateException) {
                if (e.message?.contains("Reply already submitted") == true) {
                    Log.e(TAG, "Caught 'Reply already submitted' in error() - response was already sent")
                    if (VERBOSE_LOGGING) {
                        Log.e(TAG, "Attempted error: $errorCode - $errorMessage", e)
                    }
                    hasReplied = true
                } else {
                    throw e
                }
            }
        }
    }

    override fun notImplemented() {
        synchronized(lock) {
            if (hasReplied) {
                Log.w(TAG, "Attempted to send notImplemented after reply already submitted - ignoring")
                if (VERBOSE_LOGGING) {
                    Log.w(TAG, "Stack trace:", Exception("Duplicate notImplemented call"))
                }
                return
            }
            try {
                this.result.notImplemented()
                hasReplied = true
                if (VERBOSE_LOGGING) {
                    Log.d(TAG, "Successfully sent notImplemented response")
                }
            } catch (e: IllegalStateException) {
                if (e.message?.contains("Reply already submitted") == true) {
                    Log.e(TAG, "Caught 'Reply already submitted' in notImplemented() - response was already sent")
                    hasReplied = true
                } else {
                    throw e
                }
            }
        }
    }

    fun hasAlreadyReplied(): Boolean = hasReplied
}

