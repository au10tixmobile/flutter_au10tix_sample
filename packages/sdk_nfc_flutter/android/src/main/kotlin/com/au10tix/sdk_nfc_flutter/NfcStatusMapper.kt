package com.au10tix.sdk_nfc_flutter

import com.au10tix.nfc.session.Au10NFCUpdate

/**
 * Centralized NFC status text and progress mapping
 *
 * This is the single source of truth for NFC status information.
 * All status text and progress percentages are defined here to avoid duplication
 * and ensure consistency between Dart and Kotlin code.
 */
object NfcStatusMapper {

    /**
     * Status text constants - mapped 1:1 with NFCStatus constants in Dart
     */
    private val statusTextMap = mapOf(
        Au10NFCUpdate.STATUS_SEARCHING_MRZ to "Gathering MRZ fields",
        Au10NFCUpdate.STATUS_SEARCHING_NFC to "Waiting for Passport",
        Au10NFCUpdate.STATUS_AUTHENTICATING to "Authenticating the Passport",
        Au10NFCUpdate.STATUS_EXTRACTING_DG1 to "Extracting DG1",
        Au10NFCUpdate.STATUS_EXTRACTING_DG2 to "Extracting DG2",
        Au10NFCUpdate.STATUS_EXTRACTING_DG7 to "Extracting DG7",
        Au10NFCUpdate.STATUS_EXTRACTING_DG11 to "Extracting DG11",
        Au10NFCUpdate.STATUS_EXTRACTING_DG12 to "Extracting DG12",
        Au10NFCUpdate.STATUS_EXTRACTING_DG13 to "Extracting DG13",
        Au10NFCUpdate.STATUS_CHIP_AUTHENTICATION to "Authenticating the NFC chip"
    )

    /**
     * Progress percentage mapping for each status
     */
    private val progressMap = mapOf(
        Au10NFCUpdate.STATUS_SEARCHING_MRZ to 5,
        Au10NFCUpdate.STATUS_SEARCHING_NFC to 10,
        Au10NFCUpdate.STATUS_AUTHENTICATING to 20,
        Au10NFCUpdate.STATUS_EXTRACTING_DG1 to 30,
        Au10NFCUpdate.STATUS_EXTRACTING_DG2 to 40,
        Au10NFCUpdate.STATUS_EXTRACTING_DG11 to 50,
        Au10NFCUpdate.STATUS_EXTRACTING_DG12 to 60,
        Au10NFCUpdate.STATUS_EXTRACTING_DG13 to 70,
        Au10NFCUpdate.STATUS_EXTRACTING_DG7 to 90,
        Au10NFCUpdate.STATUS_CHIP_AUTHENTICATION to 100
    )

    /**
     * Get human-readable status text for a given NFC status code
     *
     * @param status The NFC status code from Au10NFCUpdate
     * @return Human-readable status text
     */
    fun getStatusText(status: Int): String {
        return statusTextMap[status] ?: "Processing..."
    }

    /**
     * Get progress percentage for a given NFC status code
     *
     * @param status The NFC status code from Au10NFCUpdate
     * @return Progress percentage (0-100)
     */
    fun getProgress(status: Int): Int {
        return progressMap[status] ?: 0
    }

    /**
     * Data class representing NFC status information
     */
    data class StatusInfo(
        val statusCode: Int,
        val statusText: String,
        val progress: Int
    )

    /**
     * Get complete status information for a given NFC status code
     *
     * @param status The NFC status code from Au10NFCUpdate
     * @return StatusInfo containing status code, text, and progress
     */
    fun getStatusInfo(status: Int): StatusInfo {
        return StatusInfo(
            statusCode = status,
            statusText = getStatusText(status),
            progress = getProgress(status)
        )
    }
}

