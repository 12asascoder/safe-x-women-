// SAFEX Status Row
// Emergency status rows for the distress alert view

import SwiftUI

/// Status row for emergency procedures (Audio Recording, Location Shared, etc.)
struct StatusRow: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    var badge: StatusBadge?
    var isActive: Bool = true
    
    var body: some View {
        HStack(spacing: AEGISSpacing.md) {
            // Icon circle
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 44, height: 44)
                
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(iconColor)
            }
            
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: AEGISSpacing.sm) {
                    Text(title)
                        .font(AEGISFonts.headline())
                        .foregroundColor(.white)
                    
                    // Optional badge
                    if let badge = badge {
                        HStack(spacing: 4) {
                            if badge.showDot {
                                Circle()
                                    .fill(badge.color)
                                    .frame(width: 6, height: 6)
                            }
                            Text(badge.text)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(badge.color)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(badge.color.opacity(0.15))
                        .cornerRadius(AEGISRadius.small)
                    }
                }
                
                Text(subtitle)
                    .font(AEGISFonts.caption())
                    .foregroundColor(AEGISColors.textSecondary)
            }
            
            Spacer()
        }
        .padding(AEGISSpacing.lg)
        .background(AEGISColors.cardBackground)
        .cornerRadius(AEGISRadius.large)
        .overlay(
            RoundedRectangle(cornerRadius: AEGISRadius.large)
                .stroke(AEGISColors.cardBorder, lineWidth: 1)
        )
        .opacity(isActive ? 1.0 : 0.5)
    }
}

/// Badge info for status rows
struct StatusBadge {
    let text: String
    let color: Color
    var showDot: Bool = false
    
    static let recording = StatusBadge(text: "REC", color: AEGISColors.recRed, showDot: true)
    static func eta(_ minutes: Int) -> StatusBadge {
        StatusBadge(text: "ETA \(minutes) min", color: AEGISColors.successGreen)
    }
}
