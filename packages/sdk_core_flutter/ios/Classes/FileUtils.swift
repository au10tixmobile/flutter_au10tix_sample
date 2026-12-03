//
//  FileUtils.swift
//  sdk_core_flutter
//
//  Created by Shai Herman on 15/05/2022.
//

import Foundation

public class FileUtils {
    
    public static func load(fileName: String) -> Data? {
        let fileURL = URL.init(fileURLWithPath: fileName)
        do {
            let imageData = try Data(contentsOf: fileURL)
            return imageData
        } catch {
            print("Error loading image : \(error)")
        }
        return nil
    }
    public static func saveToFile(data: Data) -> Any {
        let tempDir = NSTemporaryDirectory()
        let imageName = "image_picker_\(ProcessInfo().globallyUniqueString).jpg"
        let filePath = tempDir.appending(imageName)
        if FileManager.default.createFile(atPath: filePath, contents: data, attributes: nil) {
            return filePath
        } else {
            return FlutterError(code: "image_save_failed", message: "Could not save image to disk", details: nil)
        }
    }
    public static func saveToFile(image: UIImage) -> Any {
        guard let data = image.jpegData(compressionQuality: 1.0) else {
            return FlutterError(code: "image_encoding_error", message: "Could not read image", details: nil)
        }
        return saveToFile(data: data)
    }
}
