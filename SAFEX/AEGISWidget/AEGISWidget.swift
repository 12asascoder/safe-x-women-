// SAFEX Widget Bundle
// Home Screen + Lock Screen Widgets for quick safety access

import WidgetKit
import SwiftUI

@main
struct AEGISWidgetBundle: WidgetBundle {
    var body: some Widget {
        SafetyScoreWidget()
        SOSQuickWidget()
        SafetyLockScreenWidget()
    }
}

// MARK: - Shared Data

struct SafetyEntry: TimelineEntry {
    let date: Date
    let safetyScore: Double
    let riskLevel: String
    let riskColor: String  // "green", "orange", "red"
    let city: String
    let isMonitoring: Bool
}

struct SafetyProvider: TimelineProvider {
    func placeholder(in context: Context) -> SafetyEntry {
        SafetyEntry(date: .now, safetyScore: 3.5, riskLevel: "Moderate", riskColor: "orange", city: "Chennai, TN", isMonitoring: true)
    }
    
    func getSnapshot(in context: Context, completion: @escaping (SafetyEntry) -> Void) {
        completion(SafetyEntry(date: .now, safetyScore: 3.5, riskLevel: "Moderate", riskColor: "orange", city: "Chennai, TN", isMonitoring: true))
    }
    
    func getTimeline(in context: Context, completion: @escaping (Timeline<SafetyEntry>) -> Void) {
        let entry = SafetyEntry(date: .now, safetyScore: 3.5, riskLevel: "Moderate", riskColor: "orange", city: "Chennai, TN", isMonitoring: true)
        let timeline = Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(900)))
        completion(timeline)
    }
}

// MARK: - Color Helpers

extension Color {
    static let aegisBackground = Color(red: 0.06, green: 0.08, blue: 0.14)
    static let aegisCard = Color(red: 0.09, green: 0.11, blue: 0.19)
    static let aegisBlue = Color(red: 0.29, green: 0.42, blue: 0.97)
    static let aegisGreen = Color(red: 0.20, green: 0.78, blue: 0.55)
    static let aegisOrange = Color(red: 1.0, green: 0.60, blue: 0.20)
    static let aegisRed = Color(red: 1.0, green: 0.23, blue: 0.23)
    
    static func riskColor(_ name: String) -> Color {
        switch name {
        case "green": return .aegisGreen
        case "orange": return .aegisOrange
        case "red": return .aegisRed
        default: return .aegisBlue
        }
    }
}

// ═══════════════════════════════════════════════════
// MARK: - Home Screen Widget: Safety Score (Small + Medium)
// ═══════════════════════════════════════════════════

struct SafetyScoreWidget: Widget {
    let kind = "SafetyScoreWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SafetyProvider()) { entry in
            SafetyScoreWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Safety Score")
        .description("View your current AI safety score and risk level.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct SafetyScoreWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: SafetyEntry
    
    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        case .systemMedium:
            mediumView
        default:
            smallView
        }
    }
    
    // MARK: Small Widget
    
    private var smallView: some View {
        ZStack {
            Color.aegisBackground
            
            VStack(spacing: 6) {
                // Shield icon
                HStack {
                    Image(systemName: "shield.checkered")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.aegisBlue)
                    Text("SAFEX")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(0.5)
                        .foregroundColor(.white)
                    Spacer()
                }
                
                Spacer()
                
                // Score ring
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.1), lineWidth: 5)
                        .frame(width: 64, height: 64)
                    Circle()
                        .trim(from: 0, to: 1.0 - entry.safetyScore / 10.0)
                        .stroke(Color.riskColor(entry.riskColor), style: StrokeStyle(lineWidth: 5, lineCap: .round))
                        .frame(width: 64, height: 64)
                        .rotationEffect(.degrees(-90))
                    
                    VStack(spacing: 0) {
                        Text(String(format: "%.1f", entry.safetyScore))
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)
                        Text("/10")
                            .font(.system(size: 9))
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                // Risk level
                Text(entry.riskLevel)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(Color.riskColor(entry.riskColor))
            }
            .padding(14)
        }
    }
    
    // MARK: Medium Widget
    
    private var mediumView: some View {
        ZStack {
            Color.aegisBackground
            
            HStack(spacing: 16) {
                // Left: Score
                VStack(spacing: 6) {
                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.1), lineWidth: 6)
                            .frame(width: 72, height: 72)
                        Circle()
                            .trim(from: 0, to: 1.0 - entry.safetyScore / 10.0)
                            .stroke(Color.riskColor(entry.riskColor), style: StrokeStyle(lineWidth: 6, lineCap: .round))
                            .frame(width: 72, height: 72)
                            .rotationEffect(.degrees(-90))
                        
                        VStack(spacing: 0) {
                            Text(String(format: "%.1f", entry.safetyScore))
                                .font(.system(size: 22, weight: .bold))
                                .foregroundColor(.white)
                            Text("/10")
                                .font(.system(size: 10))
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Text(entry.riskLevel)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(Color.riskColor(entry.riskColor))
                }
                
                // Right: Details
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "shield.checkered")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.aegisBlue)
                        Text("SAFEX")
                            .font(.system(size: 13, weight: .bold))
                            .tracking(0.5)
                            .foregroundColor(.white)
                    }
                    
                    statusRow(icon: "mappin.circle.fill", text: entry.city, color: .aegisBlue)
                    statusRow(icon: "mic.fill", text: entry.isMonitoring ? "Voice Guard: ON" : "Voice Guard: OFF", color: entry.isMonitoring ? .aegisGreen : .gray)
                    statusRow(icon: "shield.checkered", text: "AI Monitoring Active", color: .aegisGreen)
                    
                    Spacer()
                }
                
                Spacer()
            }
            .padding(14)
        }
    }
    
    private func statusRow(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 10))
                .foregroundColor(color)
            Text(text)
                .font(.system(size: 11))
                .foregroundColor(.white.opacity(0.8))
        }
    }
}

// ═══════════════════════════════════════════════════
// MARK: - Home Screen Widget: SOS Quick Access (Small)
// ═══════════════════════════════════════════════════

struct SOSQuickWidget: Widget {
    let kind = "SOSQuickWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SafetyProvider()) { entry in
            SOSWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Quick SOS")
        .description("One-tap access to emergency SOS.")
        .supportedFamilies([.systemSmall])
    }
}

struct SOSWidgetView: View {
    let entry: SafetyEntry
    
    var body: some View {
        ZStack {
            Color.aegisBackground
            
            VStack(spacing: 10) {
                Spacer()
                
                // SOS Circle
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [.aegisRed.opacity(0.3), .clear],
                                center: .center,
                                startRadius: 10,
                                endRadius: 50
                            )
                        )
                        .frame(width: 80, height: 80)
                    
                    Circle()
                        .fill(
                            LinearGradient(colors: [.aegisRed, Color(red: 0.8, green: 0.1, blue: 0.1)], startPoint: .top, endPoint: .bottom)
                        )
                        .frame(width: 58, height: 58)
                    
                    Text("SOS")
                        .font(.system(size: 18, weight: .black))
                        .tracking(2)
                        .foregroundColor(.white)
                }
                
                Text("Tap to open SAFEX")
                    .font(.system(size: 10))
                    .foregroundColor(.gray)
                
                Spacer()
            }
            .padding(14)
        }
    }
}

// ═══════════════════════════════════════════════════
// MARK: - Lock Screen Widgets
// ═══════════════════════════════════════════════════

struct SafetyLockScreenWidget: Widget {
    let kind = "SafetyLockScreenWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SafetyProvider()) { entry in
            SafetyLockScreenView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Safety Status")
        .description("See your safety score on the lock screen.")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

struct SafetyLockScreenView: View {
    @Environment(\.widgetFamily) var family
    let entry: SafetyEntry
    
    var body: some View {
        switch family {
        case .accessoryCircular:
            circularView
        case .accessoryRectangular:
            rectangularView
        case .accessoryInline:
            inlineView
        default:
            circularView
        }
    }
    
    // MARK: Circular (Lock Screen)
    
    private var circularView: some View {
        ZStack {
            AccessoryWidgetBackground()
            
            Gauge(value: 1.0 - entry.safetyScore / 10.0, in: 0...1) {
                Image(systemName: "shield.checkered")
                    .font(.system(size: 12))
            } currentValueLabel: {
                Text(String(format: "%.0f", entry.safetyScore))
                    .font(.system(size: 16, weight: .bold))
            }
            .gaugeStyle(.accessoryCircular)
        }
    }
    
    // MARK: Rectangular (Lock Screen)
    
    private var rectangularView: some View {
        HStack(spacing: 8) {
            // Mini gauge
            Gauge(value: 1.0 - entry.safetyScore / 10.0, in: 0...1) {
                Image(systemName: "shield.checkered")
            }
            .gaugeStyle(.accessoryCircular)
            .frame(width: 44, height: 44)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("SAFEX")
                    .font(.system(size: 12, weight: .bold))
                    .widgetAccentable()
                Text("Risk: \(entry.riskLevel)")
                    .font(.system(size: 11))
                Text(entry.city)
                    .font(.system(size: 10))
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    // MARK: Inline (Lock Screen)
    
    private var inlineView: some View {
        HStack(spacing: 4) {
            Image(systemName: "shield.checkered")
            Text("AEGIS \(entry.riskLevel) • \(String(format: "%.1f", entry.safetyScore))/10")
        }
    }
}

// MARK: - Previews

#Preview("Small Safety", as: .systemSmall) {
    SafetyScoreWidget()
} timeline: {
    SafetyEntry(date: .now, safetyScore: 3.5, riskLevel: "Moderate", riskColor: "orange", city: "Chennai, TN", isMonitoring: true)
}

#Preview("Medium Safety", as: .systemMedium) {
    SafetyScoreWidget()
} timeline: {
    SafetyEntry(date: .now, safetyScore: 3.5, riskLevel: "Moderate", riskColor: "orange", city: "Chennai, TN", isMonitoring: true)
}

#Preview("Lock Screen Circular", as: .accessoryCircular) {
    SafetyLockScreenWidget()
} timeline: {
    SafetyEntry(date: .now, safetyScore: 3.5, riskLevel: "Moderate", riskColor: "orange", city: "Chennai, TN", isMonitoring: true)
}
