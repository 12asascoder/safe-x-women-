// SAFEX Design System
// Colors, typography, and spacing constants matching the reference designs

import SwiftUI

// MARK: - Color Palette
struct AEGISColors {
    // Primary backgrounds
    static let backgroundPrimary = Color(hex: "0A0E1A")
    static let backgroundSecondary = Color(hex: "0F1322")
    static let cardBackground = Color(hex: "141929")
    static let cardBackgroundLight = Color(hex: "1A2035")
    static let cardBorder = Color(hex: "1E2640")
    
    // Accent colors
    static let accentBlue = Color(hex: "4A6CF7")
    static let accentBlueBright = Color(hex: "5B7FFF")
    static let accentBlueLight = Color(hex: "6B8AFF")
    static let accentBlueDark = Color(hex: "3A5CE7")
    
    // Status colors
    static let dangerRed = Color(hex: "FF3B3B")
    static let dangerRedDark = Color(hex: "CC2E2E")
    static let warningOrange = Color(hex: "FF9500")
    static let warningYellow = Color(hex: "FFCC00")
    static let successGreen = Color(hex: "34C759")
    static let successGreenLight = Color(hex: "30D158")
    
    // Text colors
    static let textPrimary = Color.white
    static let textSecondary = Color(hex: "8E95A9")
    static let textTertiary = Color(hex: "5A6178")
    static let textAccent = Color(hex: "4A6CF7")
    
    // Special
    static let sosRed = Color(hex: "FF2D2D")
    static let sosRedGradientStart = Color(hex: "FF4444")
    static let sosRedGradientEnd = Color(hex: "CC0000")
    static let recRed = Color(hex: "FF3B30")
    static let liveGreen = Color(hex: "30D158")
    static let shieldBlue = Color(hex: "4A6CF7")
    
    // Tab bar
    static let tabBarBackground = Color(hex: "0D1120")
    static let tabBarActive = Color(hex: "4A6CF7")
    static let tabBarInactive = Color(hex: "5A6178")
    
    // Map overlays
    static let safeZoneGreen = Color(hex: "34C759").opacity(0.3)
    static let dangerZoneRed = Color(hex: "FF3B3B").opacity(0.3)
    static let routeGreen = Color(hex: "34C759")
}

// MARK: - Typography
struct AEGISFonts {
    // Headers
    static func largeTitle() -> Font { .system(size: 34, weight: .bold) }
    static func title() -> Font { .system(size: 28, weight: .bold) }
    static func title2() -> Font { .system(size: 22, weight: .bold) }
    static func title3() -> Font { .system(size: 20, weight: .semibold) }
    
    // Body
    static func headline() -> Font { .system(size: 17, weight: .semibold) }
    static func body() -> Font { .system(size: 17, weight: .regular) }
    static func callout() -> Font { .system(size: 16, weight: .regular) }
    static func subheadline() -> Font { .system(size: 15, weight: .regular) }
    
    // Small
    static func footnote() -> Font { .system(size: 13, weight: .regular) }
    static func caption() -> Font { .system(size: 12, weight: .regular) }
    static func caption2() -> Font { .system(size: 11, weight: .regular) }
    
    // Special
    static func safetyScore() -> Font { .system(size: 56, weight: .bold) }
    static func safetyScoreUnit() -> Font { .system(size: 24, weight: .medium) }
    static func metricLarge() -> Font { .system(size: 32, weight: .bold) }
    static func labelUppercase() -> Font { .system(size: 11, weight: .bold) }
    static func tabBarLabel() -> Font { .system(size: 10, weight: .medium) }
}

// MARK: - Spacing
struct AEGISSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let xxl: CGFloat = 24
    static let xxxl: CGFloat = 32
    static let section: CGFloat = 40
}

// MARK: - Corner Radius
struct AEGISRadius {
    static let small: CGFloat = 8
    static let medium: CGFloat = 12
    static let large: CGFloat = 16
    static let xl: CGFloat = 20
    static let pill: CGFloat = 25
    static let circle: CGFloat = 100
}

// MARK: - Shadows
struct AEGISShadows {
    static let card = Color.black.opacity(0.3)
    static let glow = Color(hex: "4A6CF7").opacity(0.3)
    static let danger = Color(hex: "FF3B3B").opacity(0.4)
}
