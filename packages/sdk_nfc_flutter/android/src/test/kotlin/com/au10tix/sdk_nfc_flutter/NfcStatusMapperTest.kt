package com.au10tix.sdk_nfc_flutter

import com.au10tix.nfc.session.Au10NFCUpdate
import org.junit.Test
import org.junit.Assert.*

/**
 * Unit tests for NfcStatusMapper
 *
 * Validates that status text and progress mappings are consistent and correct
 */
class NfcStatusMapperTest {

    @Test
    fun testGetStatusText_allStatuses() {
        // Test all defined status codes
        assertEquals("Gathering MRZ fields", NfcStatusMapper.getStatusText(Au10NFCUpdate.STATUS_SEARCHING_MRZ))
        assertEquals("Waiting for Passport", NfcStatusMapper.getStatusText(Au10NFCUpdate.STATUS_SEARCHING_NFC))
        assertEquals("Authenticating the Passport", NfcStatusMapper.getStatusText(Au10NFCUpdate.STATUS_AUTHENTICATING))
        assertEquals("Extracting DG1", NfcStatusMapper.getStatusText(Au10NFCUpdate.STATUS_EXTRACTING_DG1))
        assertEquals("Extracting DG2", NfcStatusMapper.getStatusText(Au10NFCUpdate.STATUS_EXTRACTING_DG2))
        assertEquals("Extracting DG7", NfcStatusMapper.getStatusText(Au10NFCUpdate.STATUS_EXTRACTING_DG7))
        assertEquals("Extracting DG11", NfcStatusMapper.getStatusText(Au10NFCUpdate.STATUS_EXTRACTING_DG11))
        assertEquals("Extracting DG12", NfcStatusMapper.getStatusText(Au10NFCUpdate.STATUS_EXTRACTING_DG12))
        assertEquals("Extracting DG13", NfcStatusMapper.getStatusText(Au10NFCUpdate.STATUS_EXTRACTING_DG13))
        assertEquals("Authenticating the NFC chip", NfcStatusMapper.getStatusText(Au10NFCUpdate.STATUS_CHIP_AUTHENTICATION))
    }

    @Test
    fun testGetStatusText_unknownStatus() {
        // Test unknown status code returns default
        assertEquals("Processing...", NfcStatusMapper.getStatusText(999))
        assertEquals("Processing...", NfcStatusMapper.getStatusText(-1))
    }

    @Test
    fun testGetProgress_allStatuses() {
        // Test all defined progress values
        assertEquals(5, NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_SEARCHING_MRZ))
        assertEquals(10, NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_SEARCHING_NFC))
        assertEquals(20, NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_AUTHENTICATING))
        assertEquals(30, NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_EXTRACTING_DG1))
        assertEquals(40, NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_EXTRACTING_DG2))
        assertEquals(50, NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_EXTRACTING_DG11))
        assertEquals(60, NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_EXTRACTING_DG12))
        assertEquals(70, NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_EXTRACTING_DG13))
        assertEquals(90, NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_EXTRACTING_DG7))
        assertEquals(100, NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_CHIP_AUTHENTICATION))
    }

    @Test
    fun testGetProgress_unknownStatus() {
        // Test unknown status code returns 0
        assertEquals(0, NfcStatusMapper.getProgress(999))
        assertEquals(0, NfcStatusMapper.getProgress(-1))
    }

    @Test
    fun testGetProgress_isMonotonicallyIncreasing() {
        // Verify progress values increase through the workflow
        val progressSequence = listOf(
            NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_SEARCHING_MRZ),
            NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_SEARCHING_NFC),
            NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_AUTHENTICATING),
            NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_EXTRACTING_DG1),
            NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_EXTRACTING_DG2),
            NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_EXTRACTING_DG11),
            NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_EXTRACTING_DG12),
            NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_EXTRACTING_DG13),
            NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_EXTRACTING_DG7),
            NfcStatusMapper.getProgress(Au10NFCUpdate.STATUS_CHIP_AUTHENTICATION)
        )

        // Verify sequence is sorted (monotonically increasing)
        val sortedSequence = progressSequence.sorted()
        assertEquals(sortedSequence, progressSequence)
    }

    @Test
    fun testGetProgress_boundsCheck() {
        // Verify all progress values are within valid range [0, 100]
        val allStatuses = listOf(
            Au10NFCUpdate.STATUS_SEARCHING_MRZ,
            Au10NFCUpdate.STATUS_SEARCHING_NFC,
            Au10NFCUpdate.STATUS_AUTHENTICATING,
            Au10NFCUpdate.STATUS_EXTRACTING_DG1,
            Au10NFCUpdate.STATUS_EXTRACTING_DG2,
            Au10NFCUpdate.STATUS_EXTRACTING_DG7,
            Au10NFCUpdate.STATUS_EXTRACTING_DG11,
            Au10NFCUpdate.STATUS_EXTRACTING_DG12,
            Au10NFCUpdate.STATUS_EXTRACTING_DG13,
            Au10NFCUpdate.STATUS_CHIP_AUTHENTICATION
        )

        allStatuses.forEach { status ->
            val progress = NfcStatusMapper.getProgress(status)
            assertTrue("Progress $progress for status $status is out of bounds", progress in 0..100)
        }
    }

    @Test
    fun testGetStatusInfo_complete() {
        // Test complete status info object
        val statusInfo = NfcStatusMapper.getStatusInfo(Au10NFCUpdate.STATUS_AUTHENTICATING)

        assertEquals(Au10NFCUpdate.STATUS_AUTHENTICATING, statusInfo.statusCode)
        assertEquals("Authenticating the Passport", statusInfo.statusText)
        assertEquals(20, statusInfo.progress)
    }

    @Test
    fun testGetStatusInfo_unknownStatus() {
        // Test complete status info for unknown status
        val statusInfo = NfcStatusMapper.getStatusInfo(999)

        assertEquals(999, statusInfo.statusCode)
        assertEquals("Processing...", statusInfo.statusText)
        assertEquals(0, statusInfo.progress)
    }

    @Test
    fun testStatusTextNotEmpty() {
        // Verify no status text is empty
        val allStatuses = listOf(
            Au10NFCUpdate.STATUS_SEARCHING_MRZ,
            Au10NFCUpdate.STATUS_SEARCHING_NFC,
            Au10NFCUpdate.STATUS_AUTHENTICATING,
            Au10NFCUpdate.STATUS_EXTRACTING_DG1,
            Au10NFCUpdate.STATUS_EXTRACTING_DG2,
            Au10NFCUpdate.STATUS_EXTRACTING_DG7,
            Au10NFCUpdate.STATUS_EXTRACTING_DG11,
            Au10NFCUpdate.STATUS_EXTRACTING_DG12,
            Au10NFCUpdate.STATUS_EXTRACTING_DG13,
            Au10NFCUpdate.STATUS_CHIP_AUTHENTICATION
        )

        allStatuses.forEach { status ->
            val text = NfcStatusMapper.getStatusText(status)
            assertTrue("Status text for $status is empty", text.isNotEmpty())
        }
    }
}

