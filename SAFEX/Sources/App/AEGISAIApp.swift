// SAFEX: Multi-AI Predictive Safety System
// Main Application Entry Point

import SwiftUI

@main
struct AEGISAIApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var locationService = LocationService()
    @StateObject private var emergencyService = EmergencyService()
    @StateObject private var safetyPredictionService = SafetyPredictionService()
    @StateObject private var distressDetectionService = DistressDetectionService()
    @StateObject private var reportingService = ReportingService()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
                .environmentObject(locationService)
                .environmentObject(emergencyService)
                .environmentObject(safetyPredictionService)
                .environmentObject(distressDetectionService)
                .environmentObject(reportingService)
                .preferredColorScheme(.dark)
        }
    }
}
