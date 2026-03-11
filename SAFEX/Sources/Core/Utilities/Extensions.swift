// SAFEX Extensions
// Utility extensions for common SwiftUI patterns

import SwiftUI

// MARK: - Color Hex Initializer
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - View Extensions
extension View {
    /// Applies the standard AEGIS card styling
    func aegisCard(padding: CGFloat = AEGISSpacing.lg) -> some View {
        self
            .padding(padding)
            .background(AEGISColors.cardBackground)
            .cornerRadius(AEGISRadius.large)
            .overlay(
                RoundedRectangle(cornerRadius: AEGISRadius.large)
                    .stroke(AEGISColors.cardBorder, lineWidth: 1)
            )
    }
    
    /// Applies a glow effect
    func glowEffect(color: Color = AEGISColors.accentBlue, radius: CGFloat = 10) -> some View {
        self.shadow(color: color.opacity(0.5), radius: radius, x: 0, y: 0)
    }
    
    /// Applies standard horizontal padding
    func horizontalPadding() -> some View {
        self.padding(.horizontal, AEGISSpacing.lg)
    }
    
    /// Conditional modifier
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
}

// MARK: - Date Extensions
extension Date {
    /// Returns a relative time string (e.g., "12m ago", "2h ago")
    func relativeTimeString() -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}

// MARK: - String Extensions
extension String {
    /// Masks a phone number for display
    func maskedPhone() -> String {
        guard self.count >= 4 else { return self }
        let last4 = self.suffix(4)
        return "••••••\(last4)"
    }
}
