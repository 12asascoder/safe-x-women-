// SAFEX Reporting Service
// Manages incident reports and community safety data

import Foundation
import CoreLocation
import Combine

/// Manages community incident reports and safety data
class ReportingService: ObservableObject {
    @Published var reports: [IncidentReport] = IncidentReport.sampleReports
    @Published var isSubmitting: Bool = false
    @Published var selectedFilter: ReportFilter = .all
    
    init() {}
    
    /// Submits a new incident report
    func submitReport(_ report: IncidentReport) {
        isSubmitting = true
        
        // Simulate network submission
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.reports.insert(report, at: 0)
            self?.isSubmitting = false
        }
    }
    
    /// Returns filtered reports based on selected filter
    var filteredReports: [IncidentReport] {
        switch selectedFilter {
        case .all:
            return reports
        case .historicalCrime:
            return reports.filter { $0.category == .crimeTrend || $0.category == .theft }
        case .community:
            return reports.filter { $0.category == .harassment || $0.category == .suspicious }
        }
    }
    
    /// Returns the count of high-risk zones
    var highRiskZoneCount: Int {
        return 3 // Simulated
    }
}

// MARK: - Report Filter

enum ReportFilter: String, CaseIterable {
    case all = "All Reports"
    case historicalCrime = "Historical Crime"
    case community = "Community"
    
    var icon: String {
        switch self {
        case .all: return "square.grid.2x2.fill"
        case .historicalCrime: return "clock.fill"
        case .community: return "person.3.fill"
        }
    }
}

// MARK: - Incident Report Model

struct IncidentReport: Identifiable {
    let id = UUID()
    var title: String
    var description: String
    var category: IncidentCategory
    var location: String
    var coordinate: CLLocationCoordinate2D
    var timestamp: Date
    var confirmations: Int
    var comments: Int
    var isVerified: Bool
    var reporterName: String?
    
    var timeAgo: String {
        let interval = Date().timeIntervalSince(timestamp)
        let minutes = Int(interval / 60)
        let hours = Int(interval / 3600)
        
        if minutes < 60 {
            return "\(minutes)m ago"
        } else if hours < 24 {
            return "\(hours)h ago"
        } else {
            return "\(hours / 24)d ago"
        }
    }
    
    var icon: String {
        category.icon
    }
    
    var iconColor: String {
        category.color
    }
}

// MARK: - Incident Category

enum IncidentCategory: String, CaseIterable {
    case harassment = "Harassment"
    case unsafeLocation = "Unsafe Location"
    case suspicious = "Suspicious Activity"
    case poorLighting = "Poor Lighting"
    case crimeTrend = "Crime Trend"
    case theft = "Theft"
    case other = "Other"
    
    var icon: String {
        switch self {
        case .harassment: return "exclamationmark.triangle.fill"
        case .unsafeLocation: return "exclamationmark.shield.fill"
        case .suspicious: return "eye.fill"
        case .poorLighting: return "lightbulb.fill"
        case .crimeTrend: return "clock.arrow.circlepath"
        case .theft: return "lock.open.fill"
        case .other: return "questionmark.circle.fill"
        }
    }
    
    var color: String {
        switch self {
        case .harassment: return "FF3B3B"
        case .unsafeLocation: return "FF9500"
        case .suspicious: return "FF3B3B"
        case .poorLighting: return "FFCC00"
        case .crimeTrend: return "8E95A9"
        case .theft: return "FF9500"
        case .other: return "4A6CF7"
        }
    }
}

// MARK: - Sample Data

extension IncidentReport {
    static var sampleReports: [IncidentReport] {
        [
            IncidentReport(
                title: "Poor lighting reported",
                description: "Street lights are out near the SRM back gate road towards Potheri railway station.",
                category: .poorLighting,
                location: "Potheri Road, SRM KTR",
                coordinate: CLLocationCoordinate2D(latitude: 12.8231, longitude: 80.0444),
                timestamp: Date().addingTimeInterval(-720),
                confirmations: 8,
                comments: 0,
                isVerified: true
            ),
            IncidentReport(
                title: "Unsafe encounter flagged",
                description: "Suspicious activity reported near Guduvanchery bus stop area. Stay alert.",
                category: .suspicious,
                location: "Guduvanchery",
                coordinate: CLLocationCoordinate2D(latitude: 12.8300, longitude: 80.0500),
                timestamp: Date().addingTimeInterval(-2760),
                confirmations: 0,
                comments: 3,
                isVerified: false
            ),
            IncidentReport(
                title: "Historical Trend: Chain Snatching",
                description: "This area has a higher incident rate for chain snatching on weekends.",
                category: .crimeTrend,
                location: "Kattankulathur",
                coordinate: CLLocationCoordinate2D(latitude: 12.8150, longitude: 80.0350),
                timestamp: Date().addingTimeInterval(-7200),
                confirmations: 0,
                comments: 0,
                isVerified: true
            )
        ]
    }
}
