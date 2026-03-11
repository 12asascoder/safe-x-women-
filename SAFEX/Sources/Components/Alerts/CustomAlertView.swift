// SAFEX Custom Alert View
// Alert overlays and notification banners

import SwiftUI

/// Custom notification banner
struct NotificationBanner: View {
    let title: String
    let message: String
    let type: BannerType
    @Binding var isShowing: Bool
    
    enum BannerType {
        case success, warning, error, info
        
        var color: Color {
            switch self {
            case .success: return AEGISColors.successGreen
            case .warning: return AEGISColors.warningOrange
            case .error: return AEGISColors.dangerRed
            case .info: return AEGISColors.accentBlue
            }
        }
        
        var icon: String {
            switch self {
            case .success: return "checkmark.circle.fill"
            case .warning: return "exclamationmark.triangle.fill"
            case .error: return "xmark.circle.fill"
            case .info: return "info.circle.fill"
            }
        }
    }
    
    var body: some View {
        if isShowing {
            VStack {
                HStack(spacing: AEGISSpacing.md) {
                    Image(systemName: type.icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(type.color)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(AEGISFonts.headline())
                            .foregroundColor(.white)
                        
                        Text(message)
                            .font(AEGISFonts.caption())
                            .foregroundColor(AEGISColors.textSecondary)
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        withAnimation { isShowing = false }
                    }) {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(AEGISColors.textSecondary)
                    }
                }
                .padding(AEGISSpacing.lg)
                .background(AEGISColors.cardBackground)
                .cornerRadius(AEGISRadius.large)
                .overlay(
                    RoundedRectangle(cornerRadius: AEGISRadius.large)
                        .stroke(type.color.opacity(0.3), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 5)
                .padding(.horizontal, AEGISSpacing.lg)
                
                Spacer()
            }
            .transition(.move(edge: .top).combined(with: .opacity))
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    withAnimation { isShowing = false }
                }
            }
        }
    }
}
