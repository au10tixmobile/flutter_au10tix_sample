import Foundation
import UIKit
import Au10tixNFCPassportKit
import Au10tixCore

// MARK: - NFCSessionResult

struct NFCSessionResult {
    let isNfcScanned: Bool
    let imagePath: String?
    let croppedImagePath: String?
    let bacKey: String?
    let mrzData: String?
    let documentNumber: String?
    let personalData: String?
    let passportImage: UIImage?
    let signatureImage: UIImage?
    
    init(isNfcScanned: Bool = false,
         imagePath: String? = nil,
         croppedImagePath: String? = nil,
         bacKey: String? = nil,
         mrzData: String? = nil,
         documentNumber: String? = nil,
         personalData: String? = nil,
         passportImage: UIImage? = nil,
         signatureImage: UIImage? = nil) {
        self.isNfcScanned = isNfcScanned
        self.imagePath = imagePath
        self.croppedImagePath = croppedImagePath
        self.bacKey = bacKey
        self.mrzData = mrzData
        self.documentNumber = documentNumber
        self.personalData = personalData
        self.passportImage = passportImage
        self.signatureImage = signatureImage
    }
    
    init(from passportInfo: PassportInformation, mrzString: String? = nil, capturedImage: CIImage? = nil) {
        self.isNfcScanned = true
        self.bacKey = mrzString
        self.mrzData = passportInfo.passportMRZ
        self.documentNumber = passportInfo.documentNumber
        
        // Convert passport information to JSON string
        let personalDataDict: [String: Any] = [
            "firstName": passportInfo.firstName,
            "lastName": passportInfo.lastName,
            "documentNumber": passportInfo.documentNumber,
            "dateOfBirth": passportInfo.dateOfBirth,
            "documentExpiryDate": passportInfo.documentExpiryDate,
            "gender": passportInfo.gender,
            "nationality": passportInfo.nationality,
            "issuingAuthority": passportInfo.issuingAuthority,
            "personalNumber": passportInfo.personalNumber ?? NSNull()
        ]
        
        if let jsonData = try? JSONSerialization.data(withJSONObject: personalDataDict),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            self.personalData = jsonString
        } else {
            self.personalData = nil
        }
        
        // Save images to temporary files
        self.passportImage = passportInfo.passportImage
        self.signatureImage = passportInfo.signatureImage
        
        if let capturedImage = capturedImage {
            self.imagePath = Self.saveImage(capturedImage, name: "passport_frame")
        } else {
            self.imagePath = nil
        }
        
        if let passportImg = passportInfo.passportImage {
            self.croppedImagePath = Self.saveUIImage(passportImg, name: "passport_photo")
        } else {
            self.croppedImagePath = nil
        }
    }
    
    private static func saveImage(_ image: CIImage, name: String) -> String? {
        let context = CIContext()
        guard let cgImage = context.createCGImage(image, from: image.extent) else { return nil }
        let uiImage = UIImage(cgImage: cgImage)
        return saveUIImage(uiImage, name: name)
    }
    
    private static func saveUIImage(_ image: UIImage, name: String) -> String? {
        let tempDir = NSTemporaryDirectory()
        let filePath = (tempDir as NSString).appendingPathComponent("\(name)_\(UUID().uuidString).jpg")
        
        if let data = image.jpegData(compressionQuality: 0.8) {
            try? data.write(to: URL(fileURLWithPath: filePath))
            return filePath
        }
        return nil
    }
}
