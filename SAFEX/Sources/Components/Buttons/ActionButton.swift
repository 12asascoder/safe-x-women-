// SAFEX Action Button
// Reusable styled action buttons

import SwiftUI

/// Primary blue action button
struct PrimaryActionButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    var isLoading: Bool = false
    
    init(title: String, icon: String? = nil, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.isLoading = isLoading
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: AEGISSpacing.sm) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.8)
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 16, weight: .semibold))
                    }
                    
                    Text(title.uppercased())
                        .font(.system(size: 16, weight: .bold))
                        .tracking(1)
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(
                LinearGradient(
                    colors: [AEGISColors.accentBlue, AEGISColors.accentBlueDark],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(AEGISRadius.large)
            .shadow(color: AEGISShadows.glow, radius: 8, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(isLoading)
    }
}

/// Secondary dark action button (for "Share Live Trip" style)
struct SecondaryActionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: AEGISSpacing.md) {
                // Icon circle
                ZStack {
                    Circle()
                        .fill(AEGISColors.accentBlue.opacity(0.15))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AEGISColors.accentBlue)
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

/// Toggle action card (for "Voice Guard" style)
struct ToggleActionCard: View {
    let title: String
    let subtitle: String
    let icon: String
    @Binding var isOn: Bool
    
    var body: some View {
        HStack(spacing: AEGISSpacing.md) {
            // Icon circle
            ZStack {
                Circle()
                    .fill(AEGISColors.accentBlue.opacity(0.15))
                    .frame(width: 40, height: 40)
                
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(AEGISColors.accentBlue)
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
            
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(AEGISColors.accentBlue)
        }
        .padding(AEGISSpacing.lg)
        .background(AEGISColors.cardBackground)
        .cornerRadius(AEGISRadius.large)
        .overlay(
            RoundedRectangle(cornerRadius: AEGISRadius.large)
                .stroke(AEGISColors.cardBorder, lineWidth: 1)
        )
    }
}
