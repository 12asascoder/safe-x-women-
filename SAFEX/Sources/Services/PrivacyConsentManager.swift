// SAFEX Privacy Consent Manager
// Centralized, granular permission management layer (GDPR compliant)

import Foundation
import Combine

enum PrivacyPermissionType: String, CaseIterable, Codable {
    case location = "Location Tracking"
    case backgroundLocation = "Continuous Background Location"
    case contacts = "Emergency Contact Sync"
    case camera = "Autonomous Remote Camera"
    case microphone = "Environment Audio Analysis"
    case motion = "Impact & Fall Detection"
}

struct PrivacyPermission: Identifiable, Codable {
    var id: String { type.rawValue }
    let type: PrivacyPermissionType
    var isGranted: Bool
    let justification: String
}

class PrivacyConsentManager: ObservableObject {
    @Published var permissions: [PrivacyPermissionType: PrivacyPermission] = [:]
    
    // In a real app, this would be persisted to Keychain or UserDefaults securely
    init() {
        loadDefaultPermissions()
    }
    
    private func loadDefaultPermissions() {
        permissions[.location] = PrivacyPermission(
            type: .location,
            isGranted: false,
            justification: "Required to accurately route you away from high-risk paths."
        )
        
        permissions[.backgroundLocation] = PrivacyPermission(
            type: .backgroundLocation,
            isGranted: false,
            justification: "Required to detect route deviations even when your phone is in your pocket."
        )
        
        permissions[.contacts] = PrivacyPermission(
            type: .contacts,
            isGranted: false,
            justification: "Required to automatically SMS your trusted circle in an emergency."
        )
        
        permissions[.camera] = PrivacyPermission(
            type: .camera,
            isGranted: false,
            justification: "Required to stream live evidence to emergency responders during distress."
        )
        
        permissions[.microphone] = PrivacyPermission(
            type: .microphone,
            isGranted: false,
            justification: "Required to analyze environmental noise for danger anomalies."
        )
        
        permissions[.motion] = PrivacyPermission(
            type: .motion,
            isGranted: false,
            justification: "Required to passively detect sudden impacts, running, or falls."
        )
    }
    
    // MARK: - Interactions
    
    func grantPermission(for type: PrivacyPermissionType) {
        // Here we would actually trigger Apple's native prompt via ATTrackingManager or CLLocationManager
        permissions[type]?.isGranted = true
        saveState()
    }
    
    func revokePermission(for type: PrivacyPermissionType) {
        permissions[type]?.isGranted = false
        saveState()
    }
    
    func checkPermission(for type: PrivacyPermissionType) -> Bool {
        return permissions[type]?.isGranted ?? false
    }
    
    private func saveState() {
        // Persist to disk
    }
}
