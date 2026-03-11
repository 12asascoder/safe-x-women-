// SAFEX Safety Prediction Service
// Computes and publishes safety scores using the prediction engine

import Foundation
import CoreLocation
import Combine

/// Service layer for safety prediction, providing reactive safety score updates
class SafetyPredictionService: ObservableObject {
    @Published var currentPrediction: SafetyPrediction
    @Published var nearbyAlerts: [SafetyAlert] = []
    @Published var isAnalyzing: Bool = false
    
    private let engine = SafetyPredictionEngine.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        // Initialize with a default prediction
        self.currentPrediction = SafetyPrediction(
            score: 3.5,
            riskLevel: .moderate,
            factors: [],
            timestamp: Date(),
            description: "AI monitors show no immediate threats in your vicinity."
        )
        
        // Generate sample alerts
        self.nearbyAlerts = SafetyAlert.sampleAlerts
    }
    
    /// Updates the safety score for a given location
    func updateSafetyScore(for location: CLLocationCoordinate2D) {
        isAnalyzing = true
        
        // Simulate analysis delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }
            let prediction = self.engine.predictSafetyScore(
                location: location,
                recentReports: self.nearbyAlerts.count
            )
            self.currentPrediction = prediction
            self.isAnalyzing = false
        }
    }
    
    /// Observes location changes and auto-updates predictions
    func bindToLocationService(_ locationService: LocationService) {
        locationService.$currentLocation
            .compactMap { $0?.coordinate }
            .debounce(for: .seconds(2), scheduler: DispatchQueue.main)
            .sink { [weak self] coordinate in
                self?.updateSafetyScore(for: coordinate)
            }
            .store(in: &cancellables)
    }
}

// MARK: - Safety Alert Model

struct SafetyAlert: Identifiable {
    let id = UUID()
    let type: AlertType
    let title: String
    let description: String
    let location: String
    let distance: String
    let timestamp: Date
    let severity: AlertSeverity
    
    enum AlertType: String {
        case harassment = "Harassment"
        case unsafeArea = "Unsafe Area"
        case suspicious = "Suspicious Activity"
        case poorLighting = "Poor Lighting"
        case crimeTrend = "Crime Trend"
    }
    
    enum AlertSeverity {
        case low, medium, high, critical
        
        var color: String {
            switch self {
            case .low: return "34C759"
            case .medium: return "FF9500"
            case .high: return "FF3B3B"
            case .critical: return "CC0000"
            }
        }
    }
    
    var icon: String {
        switch type {
        case .harassment: return "exclamationmark.triangle.fill"
        case .unsafeArea: return "exclamationmark.shield.fill"
        case .suspicious: return "eye.fill"
        case .poorLighting: return "lightbulb.fill"
        case .crimeTrend: return "clock.arrow.circlepath"
        }
    }
    
    static var sampleAlerts: [SafetyAlert] {
        [
            SafetyAlert(
                type: .poorLighting,
                title: "Poor lighting reported",
                description: "Street lights are out near the SRM Main Gate towards Potheri railway station.",
                location: "Potheri Road",
                distance: "0.3 km",
                timestamp: Date().addingTimeInterval(-720),
                severity: .medium
            ),
            SafetyAlert(
                type: .suspicious,
                title: "Unsafe encounter flagged",
                description: "Suspicious activity reported near Guduvanchery bus stop. Stay alert.",
                location: "Guduvanchery",
                distance: "0.8 km",
                timestamp: Date().addingTimeInterval(-2760),
                severity: .high
            ),
            SafetyAlert(
                type: .crimeTrend,
                title: "Historical Trend: Chain Snatching",
                description: "This area has a higher incident rate for chain snatching on weekends.",
                location: "Kattankulathur",
                distance: "1.2 km",
                timestamp: Date().addingTimeInterval(-7200),
                severity: .low
            )
        ]
    }
}
