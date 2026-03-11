// SAFEX Constants
// App-wide configuration constants

import Foundation
import CoreLocation

struct AppConstants {
    static let appName = "SAFEX"
    static let appTagline = "Multi-AI Predictive Safety System"
    
    // Default location (SRMIST KTR Campus, Chennai)
    static let defaultLatitude: Double = 12.8231
    static let defaultLongitude: Double = 80.0444
    static let defaultLocation = CLLocationCoordinate2D(
        latitude: defaultLatitude,
        longitude: defaultLongitude
    )
    
    // Safety score thresholds
    static let safetyScoreMax: Double = 10.0
    static let lowRiskThreshold: Double = 4.0
    static let mediumRiskThreshold: Double = 6.5
    static let highRiskThreshold: Double = 8.0
    
    // Emergency
    static let emergencyCountdownSeconds: Int = 24
    static let defaultEmergencyContacts: Int = 5
    
    // Map
    static let defaultMapSpan: Double = 0.05
    static let heatmapRadius: Double = 500 // meters
    
    // API Endpoints (placeholder)
    struct API {
        static let baseURL = "https://api.SAFEX.example.com/v1"
        static let safetyScore = "/safety/score"
        static let reports = "/reports"
        static let emergencyAlert = "/emergency/alert"
        static let routes = "/routes/safe"
    }
    
    // User Defaults Keys
    struct Keys {
        static let isLoggedIn = "aegis_is_logged_in"
        static let userId = "aegis_user_id"
        static let hasSeenOnboarding = "aegis_has_seen_onboarding"
        static let voiceGuardEnabled = "aegis_voice_guard_enabled"
        static let userName = "aegis_user_name"
        static let userEmail = "aegis_user_email"
    }
}
