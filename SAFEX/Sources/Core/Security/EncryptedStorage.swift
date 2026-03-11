// SAFEX Encrypted Storage
// Secure evidence storage using CryptoKit

import Foundation
import CryptoKit

/// Manages encrypted storage for evidence files (audio, video, GPS logs)
class EncryptedStorage {
    static let shared = EncryptedStorage()
    
    private let fileManager = FileManager.default
    private let storageDirectory: URL
    private var encryptionKey: SymmetricKey
    
    private init() {
        // Create evidence locker directory
        let documentsPath = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        storageDirectory = documentsPath.appendingPathComponent("EvidenceLocker", isDirectory: true)
        
        try? fileManager.createDirectory(at: storageDirectory, withIntermediateDirectories: true)
        
        // Generate or retrieve encryption key
        if let savedKey = EncryptedStorage.loadKey() {
            encryptionKey = savedKey
        } else {
            encryptionKey = SymmetricKey(size: .bits256)
            EncryptedStorage.saveKey(encryptionKey)
        }
    }
    
    // MARK: - Key Management
    
    private static func saveKey(_ key: SymmetricKey) {
        let keyData = key.withUnsafeBytes { Data($0) }
        KeychainHelper.save(data: keyData, forKey: "aegis_encryption_key")
    }
    
    private static func loadKey() -> SymmetricKey? {
        guard let keyData = KeychainHelper.load(forKey: "aegis_encryption_key") else {
            return nil
        }
        return SymmetricKey(data: keyData)
    }
    
    // MARK: - Storage Operations
    
    /// Encrypts and stores data with a given identifier
    func store(data: Data, identifier: String) throws -> URL {
        let sealedBox = try AES.GCM.seal(data, using: encryptionKey)
        guard let combined = sealedBox.combined else {
            throw EncryptionError.encryptionFailed
        }
        
        let fileURL = storageDirectory.appendingPathComponent(identifier)
        try combined.write(to: fileURL)
        return fileURL
    }
    
    /// Retrieves and decrypts data for a given identifier
    func retrieve(identifier: String) throws -> Data {
        let fileURL = storageDirectory.appendingPathComponent(identifier)
        let encryptedData = try Data(contentsOf: fileURL)
        let sealedBox = try AES.GCM.SealedBox(combined: encryptedData)
        return try AES.GCM.open(sealedBox, using: encryptionKey)
    }
    
    /// Lists all stored evidence files
    func listEvidence() -> [EvidenceItem] {
        guard let files = try? fileManager.contentsOfDirectory(at: storageDirectory, includingPropertiesForKeys: [.creationDateKey, .fileSizeKey]) else {
            return []
        }
        
        return files.compactMap { url in
            guard let attributes = try? fileManager.attributesOfItem(atPath: url.path) else {
                return nil
            }
            return EvidenceItem(
                id: url.lastPathComponent,
                fileName: url.lastPathComponent,
                fileSize: attributes[.size] as? Int64 ?? 0,
                createdAt: attributes[.creationDate] as? Date ?? Date(),
                type: EvidenceType.from(filename: url.lastPathComponent)
            )
        }
    }
    
    /// Deletes a specific evidence file
    func delete(identifier: String) throws {
        let fileURL = storageDirectory.appendingPathComponent(identifier)
        try fileManager.removeItem(at: fileURL)
    }
}

// MARK: - Supporting Types

enum EncryptionError: Error {
    case encryptionFailed
    case decryptionFailed
    case keyNotFound
}

struct EvidenceItem: Identifiable {
    let id: String
    let fileName: String
    let fileSize: Int64
    let createdAt: Date
    let type: EvidenceType
    
    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: fileSize, countStyle: .file)
    }
}

enum EvidenceType: String {
    case audio = "audio"
    case video = "video"
    case gpsLog = "gps"
    case photo = "photo"
    case unknown = "unknown"
    
    static func from(filename: String) -> EvidenceType {
        let ext = (filename as NSString).pathExtension.lowercased()
        switch ext {
        case "m4a", "wav", "mp3": return .audio
        case "mp4", "mov": return .video
        case "json", "gpx": return .gpsLog
        case "jpg", "png", "heic": return .photo
        default: return .unknown
        }
    }
    
    var icon: String {
        switch self {
        case .audio: return "mic.fill"
        case .video: return "video.fill"
        case .gpsLog: return "location.fill"
        case .photo: return "photo.fill"
        case .unknown: return "doc.fill"
        }
    }
}

// MARK: - Keychain Helper

struct KeychainHelper {
    static func save(data: Data, forKey key: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }
    
    static func load(forKey key: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        SecItemCopyMatching(query as CFDictionary, &result)
        return result as? Data
    }
}
