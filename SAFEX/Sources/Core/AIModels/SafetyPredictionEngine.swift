// SAFEX Safety Prediction Engine
// Simulated AI risk prediction using location, time, and environmental factors

import Foundation
import CoreLocation

/// Simulated AI engine that computes safety scores based on multiple factors
class SafetyPredictionEngine {
    static let shared = SafetyPredictionEngine()
    
    private init() {}
    
    /// Computes a safety score (0-10) for a given location and time
    /// Lower score = safer, Higher score = more dangerous
    func predictSafetyScore(
        location: CLLocationCoordinate2D,
        time: Date = Date(),
        recentReports: Int = 0
    ) -> SafetyPrediction {
        // Factor 1: Time-based risk (higher risk late at night)
        let timeRisk = calculateTimeRisk(time: time)
        
        // Factor 2: Location-based risk (simulated based on coordinates)
        let locationRisk = calculateLocationRisk(location: location)
        
        // Factor 3: Report density
        let reportRisk = min(Double(recentReports) * 0.5, 3.0)
        
        // Factor 4: Environmental (simulated - lighting, foot traffic)
        let environmentalRisk = calculateEnvironmentalRisk(time: time, location: location)
        
        // Weighted combination
        let rawScore = (timeRisk * 0.3) + (locationRisk * 0.3) + (reportRisk * 0.2) + (environmentalRisk * 0.2)
        let finalScore = min(max(rawScore, 0), 10)
        
        let riskLevel = RiskLevel.from(score: finalScore)
        
        return SafetyPrediction(
            score: finalScore,
            riskLevel: riskLevel,
            factors: [
                .init(name: "Time of Day", value: timeRisk, weight: 0.3),
                .init(name: "Location History", value: locationRisk, weight: 0.3),
                .init(name: "Recent Reports", value: reportRisk, weight: 0.2),
                .init(name: "Environment", value: environmentalRisk, weight: 0.2)
            ],
            timestamp: Date(),
            description: riskLevel.description
        )
    }
    
    // MARK: - Risk Calculators
    
    private func calculateTimeRisk(time: Date) -> Double {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: time)
        
        switch hour {
        case 6...9: return 1.5   // Early morning - low risk
        case 10...16: return 1.0 // Daytime - lowest risk
        case 17...20: return 2.5 // Evening - moderate
        case 21...23: return 5.0 // Night - higher risk
        case 0...2: return 7.0   // Late night - high risk
        case 3...5: return 6.0   // Very early morning - high risk
        default: return 3.0
        }
    }
    
    private func calculateLocationRisk(location: CLLocationCoordinate2D) -> Double {
        // Simulated risk zones near SRMIST KTR Campus, Chennai
        let riskZones: [(CLLocationCoordinate2D, Double, Double)] = [
            // (center, radius in degrees, risk score)
            (CLLocationCoordinate2D(latitude: 12.8180, longitude: 80.0390), 0.01, 6.0), // Potheri Junction
            (CLLocationCoordinate2D(latitude: 12.8300, longitude: 80.0500), 0.008, 5.0), // Guduvanchery
            (CLLocationCoordinate2D(latitude: 12.8150, longitude: 80.0350), 0.01, 4.0),  // Kattankulathur
        ]
        
        var maxRisk: Double = 1.0
        for zone in riskZones {
            let distance = sqrt(
                pow(location.latitude - zone.0.latitude, 2) +
                pow(location.longitude - zone.0.longitude, 2)
            )
            if distance < zone.1 {
                let proximity = 1.0 - (distance / zone.1)
                maxRisk = max(maxRisk, zone.2 * proximity)
            }
        }
        
        return maxRisk
    }
    
    private func calculateEnvironmentalRisk(time: Date, location: CLLocationCoordinate2D) -> Double {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: time)
        
        // Simulate: dark + isolated = higher risk
        let isDark = hour < 6 || hour >= 20
        let baseRisk: Double = isDark ? 4.0 : 1.5
        
        return baseRisk
    }
}

// MARK: - Models

struct SafetyPrediction {
    let score: Double
    let riskLevel: RiskLevel
    let factors: [RiskFactor]
    let timestamp: Date
    let description: String
    
    var formattedScore: String {
        String(format: "%.1f", score)
    }
    
    var scorePercentage: Double {
        score / 10.0
    }
    
    /// Inverted: higher = safer (for progress bars)
    var safetyPercentage: Double {
        1.0 - scorePercentage
    }
}

struct RiskFactor: Identifiable {
    let id = UUID()
    let name: String
    let value: Double
    let weight: Double
}

enum RiskLevel: String {
    case low = "Low Risk"
    case moderate = "Moderate Risk"
    case elevated = "Elevated Risk"
    case high = "High Risk"
    case critical = "Critical Risk"
    
    static func from(score: Double) -> RiskLevel {
        switch score {
        case 0..<3: return .low
        case 3..<5: return .moderate
        case 5..<7: return .elevated
        case 7..<9: return .high
        default: return .critical
        }
    }
    
    var description: String {
        switch self {
        case .low: return "AI monitors show no immediate threats in your vicinity."
        case .moderate: return "Some risk factors detected. Stay alert and aware of surroundings."
        case .elevated: return "Elevated risk factors present. Consider safer alternatives."
        case .high: return "High risk detected. Avoid this area if possible."
        case .critical: return "Critical safety concern. Seek safe location immediately."
        }
    }
    
    var statusText: String {
        switch self {
        case .low: return "Stable"
        case .moderate: return "Caution"
        case .elevated: return "Alert"
        case .high: return "Warning"
        case .critical: return "Danger"
        }
    }
    
    var badgeText: String {
        switch self {
        case .low: return "Low Risk Safety Score"
        case .moderate: return "Moderate Risk Score"
        case .elevated: return "Elevated Risk Score"
        case .high: return "High Risk Score"
        case .critical: return "Critical Risk Score"
        }
    }
}
