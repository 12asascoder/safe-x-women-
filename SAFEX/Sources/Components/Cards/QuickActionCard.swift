// SAFEX Quick Action Card
// Quick action list items for the home dashboard

import SwiftUI

/// Quick action card for the dashboard
struct QuickActionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let iconColor: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: AEGISSpacing.md) {
                ZStack {
                    Circle()
                        .fill(iconColor.opacity(0.15))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(iconColor)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AEGISFonts.headline())
                        .foregroundColor(.white)
                    
                    Text(subtitle)
                        .font(AEGISFonts.caption())
                        .foregroundColor(AEGISColors.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(AEGISColors.textTertiary)
            }
            .padding(AEGISSpacing.lg)
            .background(AEGISColors.cardBackground)
            .cornerRadius(AEGISRadius.large)
            .overlay(
                RoundedRectangle(cornerRadius: AEGISRadius.large)
                    .stroke(AEGISColors.cardBorder, lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}
