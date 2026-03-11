// SAFEX Map Components
// Map overlays and annotations for safety visualization

import SwiftUI
import MapKit

/// Heatmap-style circle overlay for safety zones
struct HeatmapAnnotation: View {
    let riskLevel: RiskLevel
    var size: CGFloat = 100
    @State private var isAnimating = false
    
    private var color: Color {
        switch riskLevel {
        case .low, .moderate: return AEGISColors.successGreen
        case .elevated: return AEGISColors.warningOrange
        case .high, .critical: return AEGISColors.dangerRed
        }
    }
    
    var body: some View {
        ZStack {
            // Outer pulse ring
            Circle()
                .fill(color.opacity(0.1))
                .frame(width: size * 1.5, height: size * 1.5)
                .scaleEffect(isAnimating ? 1.2 : 1.0)
                .opacity(isAnimating ? 0.0 : 0.3)
            
            // Middle ring
            Circle()
                .fill(color.opacity(0.2))
                .frame(width: size, height: size)
            
            // Inner solid
            Circle()
                .fill(color.opacity(0.4))
                .frame(width: size * 0.5, height: size * 0.5)
            
            // Center dot
            Circle()
                .fill(color)
                .frame(width: 12, height: 12)
                .shadow(color: color.opacity(0.5), radius: 4)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: false)) {
                isAnimating = true
            }
        }
    }
}

/// Risk alert floating badge
struct RiskAlertBadge: View {
    let message: String
    var severity: AlertSeverity = .high
    
    private var bgColor: Color {
        switch severity {
        case .high, .critical: return AEGISColors.dangerRed
        case .medium: return AEGISColors.warningOrange
        case .low: return AEGISColors.warningYellow
        }
    }
    
    enum AlertSeverity {
        case low, medium, high, critical
    }
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.white)
            
            Text(message.uppercased())
                .font(.system(size: 11, weight: .bold))
                .tracking(0.5)
                .foregroundColor(.white)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(bgColor.opacity(0.9))
        .cornerRadius(AEGISRadius.small)
        .shadow(color: bgColor.opacity(0.4), radius: 4, x: 0, y: 2)
    }
}

/// Guardian pin annotation
struct GuardianAnnotation: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(AEGISColors.successGreen)
                .frame(width: 32, height: 32)
            
            Image(systemName: "shield.checkered")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
        }
        .shadow(color: AEGISColors.successGreen.opacity(0.4), radius: 4)
    }
}

/// Police/Hospital annotation
struct SafetyPointAnnotation: View {
    enum PointType {
        case police
        case hospital
        
        var icon: String {
            switch self {
            case .police: return "shield.fill"
            case .hospital: return "cross.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .police: return AEGISColors.accentBlue
            case .hospital: return AEGISColors.dangerRed
            }
        }
    }
    
    let type: PointType
    
    var body: some View {
        ZStack {
            Circle()
                .fill(type.color)
                .frame(width: 28, height: 28)
            
            Image(systemName: type.icon)
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(.white)
        }
        .shadow(color: type.color.opacity(0.3), radius: 3)
    }
}

/// Map location data model
struct SafetyMapAnnotation: Identifiable {
    let id = UUID()
    let coordinate: CLLocationCoordinate2D
    let type: AnnotationType
    let title: String
    
    enum AnnotationType {
        case safeZone
        case dangerZone
        case guardian
        case police
        case hospital
        case userLocation
    }
}
