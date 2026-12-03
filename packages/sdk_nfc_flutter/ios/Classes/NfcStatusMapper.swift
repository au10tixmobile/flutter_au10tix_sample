import Foundation

/// Centralized NFC status text and progress mapping
///
/// This is the single source of truth for NFC status information on iOS.
/// All status text and progress percentages are defined here to avoid duplication
/// and ensure consistency between Dart and Swift code.
class NfcStatusMapper {
    
    // MARK: - Status Code Constants (matching Au10NFCUpdate)
    
    static let STATUS_SEARCHING_MRZ = 100
    static let STATUS_SEARCHING_NFC = 101
    static let STATUS_AUTHENTICATING = 102
    static let STATUS_EXTRACTING_DG1 = 103
    static let STATUS_EXTRACTING_DG2 = 104
    static let STATUS_EXTRACTING_DG7 = 105
    static let STATUS_EXTRACTING_DG11 = 106
    static let STATUS_EXTRACTING_DG12 = 107
    static let STATUS_EXTRACTING_DG13 = 108
    static let STATUS_CHIP_AUTHENTICATION = 109
    
    // MARK: - Status Text Mapping
    
    private static let statusTextMap: [Int: String] = [
        STATUS_SEARCHING_MRZ: "Gathering MRZ fields",
        STATUS_SEARCHING_NFC: "Waiting for Passport",
        STATUS_AUTHENTICATING: "Authenticating the Passport",
        STATUS_EXTRACTING_DG1: "Extracting DG1",
        STATUS_EXTRACTING_DG2: "Extracting DG2",
        STATUS_EXTRACTING_DG7: "Extracting DG7",
        STATUS_EXTRACTING_DG11: "Extracting DG11",
        STATUS_EXTRACTING_DG12: "Extracting DG12",
        STATUS_EXTRACTING_DG13: "Extracting DG13",
        STATUS_CHIP_AUTHENTICATION: "Authenticating the NFC chip"
    ]
    
    // MARK: - Progress Mapping
    
    private static let progressMap: [Int: Int] = [
        STATUS_SEARCHING_MRZ: 5,
        STATUS_SEARCHING_NFC: 10,
        STATUS_AUTHENTICATING: 20,
        STATUS_EXTRACTING_DG1: 30,
        STATUS_EXTRACTING_DG2: 40,
        STATUS_EXTRACTING_DG11: 50,
        STATUS_EXTRACTING_DG12: 60,
        STATUS_EXTRACTING_DG13: 70,
        STATUS_EXTRACTING_DG7: 90,
        STATUS_CHIP_AUTHENTICATION: 100
    ]
    
    // MARK: - Public Methods
    
    /// Get human-readable status text for a given NFC status code
    ///
    /// - Parameter statusCode: The NFC status code
    /// - Returns: Human-readable status text
    static func getStatusText(for statusCode: Int) -> String {
        return statusTextMap[statusCode] ?? "Processing..."
    }
    
    /// Get progress percentage for a given NFC status code
    ///
    /// - Parameter statusCode: The NFC status code
    /// - Returns: Progress percentage (0-100)
    static func getProgress(for statusCode: Int) -> Int {
        return progressMap[statusCode] ?? 0
    }
    
    /// Get complete status information for a given NFC status code
    ///
    /// - Parameter statusCode: The NFC status code
    /// - Returns: StatusInfo containing status code, text, and progress
    static func getStatusInfo(for statusCode: Int) -> StatusInfo {
        return StatusInfo(
            statusCode: statusCode,
            statusText: getStatusText(for: statusCode),
            progress: getProgress(for: statusCode)
        )
    }
}

// MARK: - StatusInfo

/// Data structure representing NFC status information
struct StatusInfo {
    let statusCode: Int
    let statusText: String
    let progress: Int
}
