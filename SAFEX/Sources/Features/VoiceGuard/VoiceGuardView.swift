// SAFEX Voice Guard View
// Speech Emotion Recognition & Distress Detection UI (Thesis Section 4.2)

import SwiftUI

struct VoiceGuardView: View {
    @EnvironmentObject var distressDetectionService: DistressDetectionService
    @EnvironmentObject var emergencyService: EmergencyService
    @EnvironmentObject var locationService: LocationService
    @Environment(\.dismiss) var dismiss
    
    @State private var waveformPhase: Double = 0
    @State private var pulseScale: CGFloat = 1.0
    @State private var showDistressAlert = false
    
    private let distressPhrases = [
        "Help", "Help me", "Stop", "Let me go",
        "Someone help", "Call police", "Fire",
        "Leave me alone", "Get away", "Don't touch me"
    ]
    
    var body: some View {
        ZStack {
            AEGISColors.backgroundPrimary.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: AEGISSpacing.xl) {
                    // Header
                    header
                    
                    // Waveform Visualizer
                    waveformSection
                    
                    // Detection Status
                    detectionStatusCard
                    
                    // AI Capabilities
                    aiCapabilitiesSection
                    
                    // Monitored Keywords
                    keywordsSection
                    
                    Spacer().frame(height: 20)
                }
                .padding(.horizontal, AEGISSpacing.lg)
            }
        }
        .fullScreenCover(isPresented: $showDistressAlert) {
            DistressAlertView()
                .environmentObject(emergencyService)
                .environmentObject(locationService)
        }
    }
    
    // MARK: - Header
    
    private var header: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 36, height: 36)
                    .background(AEGISColors.cardBackground)
                    .cornerRadius(18)
            }
            
            Spacer()
            
            VStack(spacing: 2) {
                Text("Voice Guard")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
                Text("Behavioral Distress Detection AI")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(AEGISColors.accentBlue)
            }
            
            Spacer()
            
            // Status indicator
            Circle()
                .fill(distressDetectionService.isMonitoring ? AEGISColors.successGreen : AEGISColors.textTertiary)
                .frame(width: 12, height: 12)
                .scaleEffect(distressDetectionService.isMonitoring ? pulseScale : 1.0)
                .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: pulseScale)
                .onAppear { pulseScale = 1.3 }
        }
        .padding(.top, AEGISSpacing.md)
    }
    
    // MARK: - Waveform
    
    private var waveformSection: some View {
        VStack(spacing: AEGISSpacing.lg) {
            // Central mic icon
            ZStack {
                // Pulse rings
                ForEach(0..<3, id: \.self) { i in
                    Circle()
                        .stroke(
                            distressDetectionService.isMonitoring
                            ? AEGISColors.accentBlue.opacity(0.2 - Double(i) * 0.06)
                            : AEGISColors.textTertiary.opacity(0.1),
                            lineWidth: 1.5
                        )
                        .frame(width: CGFloat(100 + i * 40), height: CGFloat(100 + i * 40))
                        .scaleEffect(distressDetectionService.isMonitoring ? 1.05 : 1.0)
                        .animation(
                            .easeInOut(duration: 1.5 + Double(i) * 0.3)
                            .repeatForever(autoreverses: true)
                            .delay(Double(i) * 0.2),
                            value: distressDetectionService.isMonitoring
                        )
                }
                
                // Mic button
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        distressDetectionService.toggleMonitoring()
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(
                                distressDetectionService.isMonitoring
                                ? LinearGradient(colors: [AEGISColors.accentBlue, AEGISColors.accentBlueBright], startPoint: .topLeading, endPoint: .bottomTrailing)
                                : LinearGradient(colors: [AEGISColors.cardBackground, AEGISColors.cardBackgroundLight], startPoint: .topLeading, endPoint: .bottomTrailing)
                            )
                            .frame(width: 80, height: 80)
                            .shadow(color: distressDetectionService.isMonitoring ? AEGISColors.accentBlue.opacity(0.4) : .clear, radius: 15)
                        
                        Image(systemName: distressDetectionService.isMonitoring ? "mic.fill" : "mic.slash.fill")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
            }
            .frame(height: 200)
            
            // Waveform bars
            if distressDetectionService.isMonitoring {
                HStack(spacing: 3) {
                    ForEach(0..<30, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(barColor(for: i))
                            .frame(width: 5, height: barHeight(for: i))
                            .animation(
                                .easeInOut(duration: 0.3 + Double.random(in: 0...0.4))
                                .repeatForever(autoreverses: true)
                                .delay(Double(i) * 0.05),
                                value: distressDetectionService.isMonitoring
                            )
                    }
                }
                .frame(height: 50)
                .transition(.opacity.combined(with: .scale))
            }
            
            // Toggle label
            Text(distressDetectionService.isMonitoring ? "Monitoring Active — Analyzing Audio" : "Tap to start Voice Guard")
                .font(AEGISFonts.caption())
                .foregroundColor(distressDetectionService.isMonitoring ? AEGISColors.successGreen : AEGISColors.textSecondary)
        }
    }
    
    private func barHeight(for index: Int) -> CGFloat {
        distressDetectionService.isMonitoring
        ? CGFloat.random(in: 8...45)
        : 8
    }
    
    private func barColor(for index: Int) -> Color {
        let level = distressDetectionService.audioLevel
        if level > 0.7 {
            return AEGISColors.dangerRed
        } else if level > 0.4 {
            return AEGISColors.warningOrange
        }
        return AEGISColors.accentBlue
    }
    
    // MARK: - Detection Status
    
    private var detectionStatusCard: some View {
        VStack(spacing: AEGISSpacing.md) {
            HStack {
                Text("Detection Status")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
                Text(distressDetectionService.isDistressDetected ? "ALERT" : "NORMAL")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1)
                    .foregroundColor(distressDetectionService.isDistressDetected ? AEGISColors.dangerRed : AEGISColors.successGreen)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(
                        (distressDetectionService.isDistressDetected ? AEGISColors.dangerRed : AEGISColors.successGreen).opacity(0.15)
                    )
                    .cornerRadius(AEGISRadius.pill)
            }
            
            Divider().background(AEGISColors.cardBorder)
            
            StatusMetricRow(label: "Voice Emotion", value: "Neutral", icon: "waveform", color: AEGISColors.successGreen)
            StatusMetricRow(label: "Speech Keywords", value: "None detected", icon: "text.bubble", color: AEGISColors.successGreen)
            StatusMetricRow(label: "Tone Analysis", value: "Calm", icon: "speaker.wave.2", color: AEGISColors.successGreen)
            StatusMetricRow(label: "Motion Pattern", value: "Normal gait", icon: "figure.walk", color: AEGISColors.successGreen)
            StatusMetricRow(label: "Confidence", value: String(format: "%.0f%%", distressDetectionService.confidenceLevel * 100), icon: "brain", color: AEGISColors.accentBlue)
        }
        .padding(AEGISSpacing.lg)
        .background(AEGISColors.cardBackground)
        .cornerRadius(AEGISRadius.large)
        .overlay(
            RoundedRectangle(cornerRadius: AEGISRadius.large).stroke(AEGISColors.cardBorder, lineWidth: 1)
        )
    }
    
    // MARK: - AI Capabilities
    
    private var aiCapabilitiesSection: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            Text("AI Capabilities")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: AEGISSpacing.sm) {
                AICapabilityRow(icon: "waveform.path", title: "Speech Emotion Recognition", desc: "Detects fear, panic, aggression in voice", active: distressDetectionService.isMonitoring)
                AICapabilityRow(icon: "text.magnifyingglass", title: "Keyword Detection", desc: "Monitors for distress phrases in speech", active: distressDetectionService.isMonitoring)
                AICapabilityRow(icon: "iphone.radiowaves.left.and.right", title: "Motion Analysis", desc: "Detects sudden movement or abnormal activity", active: distressDetectionService.isMonitoring)
                AICapabilityRow(icon: "bolt.shield.fill", title: "Auto Emergency Trigger", desc: "Activates SOS when distress confirmed", active: distressDetectionService.isMonitoring)
            }
        }
    }
    
    // MARK: - Keywords
    
    private var keywordsSection: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            Text("Monitored Distress Phrases")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
            
            FlowLayout(spacing: 8) {
                ForEach(distressPhrases, id: \.self) { phrase in
                    Text(phrase)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(AEGISColors.textSecondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(AEGISColors.cardBackground)
                        .cornerRadius(AEGISRadius.pill)
                        .overlay(
                            RoundedRectangle(cornerRadius: AEGISRadius.pill).stroke(AEGISColors.cardBorder, lineWidth: 1)
                        )
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct StatusMetricRow: View {
    let label: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color)
                .frame(width: 28)
            
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(AEGISColors.textSecondary)
            
            Spacer()
            
            Text(value)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
        }
        .padding(.vertical, 2)
    }
}

struct AICapabilityRow: View {
    let icon: String
    let title: String
    let desc: String
    let active: Bool
    
    var body: some View {
        HStack(spacing: AEGISSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(active ? AEGISColors.accentBlue : AEGISColors.textTertiary)
                .frame(width: 36, height: 36)
                .background(active ? AEGISColors.accentBlue.opacity(0.12) : AEGISColors.cardBackground)
                .cornerRadius(AEGISRadius.medium)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                Text(desc)
                    .font(.system(size: 11))
                    .foregroundColor(AEGISColors.textTertiary)
            }
            
            Spacer()
            
            Circle()
                .fill(active ? AEGISColors.successGreen : AEGISColors.textTertiary.opacity(0.3))
                .frame(width: 8, height: 8)
        }
        .padding(AEGISSpacing.md)
        .background(AEGISColors.cardBackground)
        .cornerRadius(AEGISRadius.medium)
        .overlay(RoundedRectangle(cornerRadius: AEGISRadius.medium).stroke(AEGISColors.cardBorder, lineWidth: 1))
    }
}

// MARK: - Flow Layout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = layout(proposal: proposal, subviews: subviews)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y), proposal: .unspecified)
        }
    }
    
    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth && x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
        }
        
        return (CGSize(width: maxWidth, height: y + rowHeight), positions)
    }
}
