// SAFEX Safety Metric Card
// Safety rating and ETA cards for navigation view

import SwiftUI

/// Compact metric card (Safety Rating / ETA) displayed over the map
struct SafetyMetricCard: View {
    let icon: String
    let iconColor: Color
    let label: String
    let value: String
    let unit: String
    var valueColor: Color = .white
    var unitColor: Color = AEGISColors.textSecondary
    
    var body: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.sm) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(iconColor)
                
                Text(label.uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .tracking(0.5)
                    .foregroundColor(AEGISColors.textSecondary)
            }
            
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(AEGISFonts.metricLarge())
                    .foregroundColor(valueColor)
                
                Text(unit.uppercased())
                    .font(.system(size: 11, weight: .bold))
                    .tracking(0.5)
                    .foregroundColor(unitColor)
            }
        }
        .padding(AEGISSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AEGISColors.cardBackground.opacity(0.95))
        .cornerRadius(AEGISRadius.large)
        .overlay(
            RoundedRectangle(cornerRadius: AEGISRadius.large)
                .stroke(AEGISColors.cardBorder, lineWidth: 1)
        )
    }
}
