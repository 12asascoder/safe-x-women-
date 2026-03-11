// SAFEX Safety Heatmap View
// Full-screen safety heatmap with overlays

import SwiftUI
import MapKit

struct SafetyHeatmapView: View {
    @EnvironmentObject var locationService: LocationService
    @EnvironmentObject var safetyPredictionService: SafetyPredictionService
    
    @State private var position: MapCameraPosition = .region(MKCoordinateRegion(
        center: AppConstants.defaultLocation,
        span: MKCoordinateSpan(latitudeDelta: 0.04, longitudeDelta: 0.04)
    ))
    
    // Simulated safety zone annotations near SRMIST KTR
    let zones: [SafetyMapAnnotation] = [
        SafetyMapAnnotation(
            coordinate: CLLocationCoordinate2D(latitude: 12.8231, longitude: 80.0444),
            type: .safeZone,
            title: "Safe Zone - SRM Campus"
        ),
        SafetyMapAnnotation(
            coordinate: CLLocationCoordinate2D(latitude: 12.8180, longitude: 80.0390),
            type: .dangerZone,
            title: "High Risk - Potheri Junction"
        ),
        SafetyMapAnnotation(
            coordinate: CLLocationCoordinate2D(latitude: 12.8150, longitude: 80.0350),
            type: .safeZone,
            title: "Safe Zone - Kattankulathur"
        ),
        SafetyMapAnnotation(
            coordinate: CLLocationCoordinate2D(latitude: 12.8350, longitude: 80.0550),
            type: .police,
            title: "Chengalpattu Police Station"
        ),
        SafetyMapAnnotation(
            coordinate: CLLocationCoordinate2D(latitude: 12.8240, longitude: 80.0460),
            type: .hospital,
            title: "SRM Medical College Hospital"
        ),
    ]
    
    var body: some View {
        ZStack {
            // Full screen map
            Map(position: $position) {
                ForEach(zones) { zone in
                    Annotation(zone.title, coordinate: zone.coordinate) {
                        switch zone.type {
                        case .safeZone:
                            HeatmapAnnotation(riskLevel: .low, size: 80)
                        case .dangerZone:
                            HeatmapAnnotation(riskLevel: .high, size: 80)
                        case .police:
                            SafetyPointAnnotation(type: .police)
                        case .hospital:
                            SafetyPointAnnotation(type: .hospital)
                        case .guardian:
                            GuardianAnnotation()
                        default:
                            HeatmapAnnotation(riskLevel: .moderate, size: 60)
                        }
                    }
                }
            }
            .colorScheme(.dark)
            .ignoresSafeArea()
            
            // Legend
            VStack {
                Spacer()
                legendView
                    .padding(.bottom, 100)
            }
        }
    }
    
    private var legendView: some View {
        HStack(spacing: AEGISSpacing.lg) {
            legendItem(color: AEGISColors.successGreen, label: "Safe")
            legendItem(color: AEGISColors.warningOrange, label: "Moderate")
            legendItem(color: AEGISColors.dangerRed, label: "High Risk")
            legendItem(color: AEGISColors.accentBlue, label: "Police")
        }
        .padding(AEGISSpacing.md)
        .background(AEGISColors.cardBackground.opacity(0.9))
        .cornerRadius(AEGISRadius.large)
        .padding(.horizontal, AEGISSpacing.lg)
    }
    
    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(label)
                .font(AEGISFonts.caption2())
                .foregroundColor(AEGISColors.textSecondary)
        }
    }
}
