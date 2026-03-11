// SAFEX Safety Score Card
// Current Status card matching the home dashboard design

import SwiftUI

/// Safety score card showing current risk assessment
struct SafetyScoreCard: View {
    let score: Double
    let riskLevel: RiskLevel
    let description: String
    var environmentalStatus: String = "Stable"
    
    private var scoreColor: Color {
        switch riskLevel {
        case .low: return AEGISColors.successGreen
        case .moderate: return AEGISColors.successGreen
        case .elevated: return AEGISColors.warningOrange
        case .high: return AEGISColors.dangerRed
        case .critical: return AEGISColors.dangerRed
        }
    }
    
    private var progressValue: Double {
        return 1.0 - (score / 10.0)
    }
    
    var body: some View {
        VStack(spacing: AEGISSpacing.lg) {
            // "CURRENT STATUS" label
            Text("CURRENT STATUS")
                .font(AEGISFonts.labelUppercase())
                .tracking(2)
                .foregroundColor(AEGISColors.textSecondary)
            
            // Large score display
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Text(String(format: "%.1f", score))
                    .font(AEGISFonts.safetyScore())
                    .foregroundColor(.white)
                
                Text("/10")
                    .font(AEGISFonts.safetyScoreUnit())
                    .foregroundColor(AEGISColors.textSecondary)
            }
            
            // Risk badge
            HStack(spacing: 6) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 12))
                    .foregroundColor(scoreColor)
                
                Text(riskLevel.badgeText)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(scoreColor)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(scoreColor.opacity(0.15))
            .cornerRadius(AEGISRadius.pill)
            
            Divider()
                .background(AEGISColors.cardBorder)
                .padding(.vertical, AEGISSpacing.xs)
            
            // Environmental Safety
            VStack(alignment: .leading, spacing: AEGISSpacing.sm) {
                HStack {
                    Text("Environmental Safety")
                        .font(AEGISFonts.subheadline())
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Text(environmentalStatus)
                        .font(AEGISFonts.subheadline())
                        .foregroundColor(AEGISColors.textSecondary)
                }
                
                // Progress bar
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(AEGISColors.cardBorder)
                            .frame(height: 6)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [AEGISColors.accentBlue, AEGISColors.accentBlueBright],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * progressValue, height: 6)
                    }
                }
                .frame(height: 6)
                
                // AI description
                Text(description)
                    .font(AEGISFonts.caption())
                    .foregroundColor(AEGISColors.textSecondary)
                    .lineLimit(2)
            }
        }
        .padding(AEGISSpacing.xl)
        .background(AEGISColors.cardBackground)
        .cornerRadius(AEGISRadius.large)
        .overlay(
            RoundedRectangle(cornerRadius: AEGISRadius.large)
                .stroke(AEGISColors.cardBorder, lineWidth: 1)
        )
    }
}
