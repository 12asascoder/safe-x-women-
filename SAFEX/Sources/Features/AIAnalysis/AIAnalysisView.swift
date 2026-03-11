// SAFEX Analysis View
// Multi-factor risk prediction breakdown (Thesis Section 4.1)

import SwiftUI

struct AIAnalysisView: View {
    @EnvironmentObject var safetyPredictionService: SafetyPredictionService
    @Environment(\.dismiss) var dismiss
    @State private var appeared = false
    
    var body: some View {
        ZStack {
            AEGISColors.backgroundPrimary.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: AEGISSpacing.xl) {
                    header
                    scoreGauge
                    factorsBreakdown
                    algorithmInfo
                    dataSourcesSection
                    Spacer().frame(height: 20)
                }.padding(.horizontal, AEGISSpacing.lg)
            }
        }
        .onAppear { withAnimation(.easeOut(duration: 0.6)) { appeared = true } }
    }
    
    private var header: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left").font(.system(size: 16, weight: .semibold)).foregroundColor(.white)
                    .frame(width: 36, height: 36).background(AEGISColors.cardBackground).cornerRadius(18)
            }
            Spacer()
            VStack(spacing: 2) {
                Text("AI Risk Analysis").font(.system(size: 17, weight: .bold)).foregroundColor(.white)
                Text("Predictive Risk Intelligence").font(.system(size: 10, weight: .medium)).foregroundColor(AEGISColors.accentBlue)
            }
            Spacer()
            Image(systemName: "brain").font(.system(size: 18)).foregroundColor(AEGISColors.accentBlue)
        }.padding(.top, AEGISSpacing.md)
    }
    
    private var scoreGauge: some View {
        let prediction = safetyPredictionService.currentPrediction
        return VStack(spacing: AEGISSpacing.md) {
            ZStack {
                Circle().stroke(AEGISColors.cardBorder, lineWidth: 8).frame(width: 140, height: 140)
                Circle().trim(from: 0, to: appeared ? prediction.safetyPercentage : 0)
                    .stroke(scoreColor(prediction.score), style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .frame(width: 140, height: 140).rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 1.0), value: appeared)
                VStack(spacing: 2) {
                    Text(prediction.formattedScore).font(.system(size: 36, weight: .bold)).foregroundColor(.white)
                    Text("/ 10").font(.system(size: 14)).foregroundColor(AEGISColors.textTertiary)
                }
            }
            Text(prediction.riskLevel.rawValue).font(.system(size: 16, weight: .bold))
                .foregroundColor(scoreColor(prediction.score))
            Text(prediction.description).font(AEGISFonts.caption())
                .foregroundColor(AEGISColors.textSecondary).multilineTextAlignment(.center).padding(.horizontal)
        }
        .padding(AEGISSpacing.xl)
        .frame(maxWidth: .infinity)
        .background(AEGISColors.cardBackground).cornerRadius(AEGISRadius.large)
        .overlay(RoundedRectangle(cornerRadius: AEGISRadius.large).stroke(AEGISColors.cardBorder, lineWidth: 1))
    }
    
    private func scoreColor(_ score: Double) -> Color {
        switch score {
        case 0..<3: return AEGISColors.successGreen
        case 3..<5: return AEGISColors.warningOrange
        case 5..<7: return Color(hex: "FF6B35")
        default: return AEGISColors.dangerRed
        }
    }
    
    private var factorsBreakdown: some View {
        let prediction = safetyPredictionService.currentPrediction
        return VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            Text("Risk Factor Breakdown").font(.system(size: 15, weight: .bold)).foregroundColor(.white)
            ForEach(prediction.factors) { factor in
                VStack(spacing: 6) {
                    HStack {
                        Image(systemName: factorIcon(factor.name)).font(.system(size: 14)).foregroundColor(AEGISColors.accentBlue)
                        Text(factor.name).font(.system(size: 13, weight: .semibold)).foregroundColor(.white)
                        Spacer()
                        Text(String(format: "%.1f", factor.value)).font(.system(size: 13, weight: .bold)).foregroundColor(.white)
                        Text("(\(Int(factor.weight * 100))%)").font(.system(size: 11)).foregroundColor(AEGISColors.textTertiary)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3).fill(AEGISColors.cardBorder).frame(height: 6)
                            RoundedRectangle(cornerRadius: 3).fill(scoreColor(factor.value))
                                .frame(width: appeared ? geo.size.width * min(factor.value / 10.0, 1.0) : 0, height: 6)
                                .animation(.easeOut(duration: 0.8).delay(0.2), value: appeared)
                        }
                    }.frame(height: 6)
                }
                .padding(AEGISSpacing.md).background(AEGISColors.cardBackground).cornerRadius(AEGISRadius.medium)
                .overlay(RoundedRectangle(cornerRadius: AEGISRadius.medium).stroke(AEGISColors.cardBorder, lineWidth: 1))
            }
        }
    }
    
    private func factorIcon(_ name: String) -> String {
        switch name {
        case "Time of Day": return "clock.fill"
        case "Location History": return "mappin.circle.fill"
        case "Recent Reports": return "exclamationmark.bubble.fill"
        case "Environment": return "sun.max.fill"
        default: return "chart.bar.fill"
        }
    }
    
    private var algorithmInfo: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            Text("ML Algorithms Used").font(.system(size: 15, weight: .bold)).foregroundColor(.white)
            HStack(spacing: AEGISSpacing.sm) {
                algoBadge("Random Forest")
                algoBadge("Gradient Boosting")
                algoBadge("Neural Networks")
            }
        }
    }
    
    private func algoBadge(_ name: String) -> some View {
        Text(name).font(.system(size: 11, weight: .semibold)).foregroundColor(AEGISColors.accentBlue)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(AEGISColors.accentBlue.opacity(0.1)).cornerRadius(AEGISRadius.pill)
            .overlay(RoundedRectangle(cornerRadius: AEGISRadius.pill).stroke(AEGISColors.accentBlue.opacity(0.3), lineWidth: 1))
    }
    
    private var dataSourcesSection: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            Text("Data Sources").font(.system(size: 15, weight: .bold)).foregroundColor(.white)
            dataRow(icon: "clock.arrow.circlepath", title: "Historical Crime Reports", desc: "Pattern analysis from crime databases")
            dataRow(icon: "clock.fill", title: "Time-of-Day Patterns", desc: "Risk levels vary by hour")
            dataRow(icon: "person.3.fill", title: "Population Density", desc: "Crowd-sourced density mapping")
            dataRow(icon: "lightbulb.fill", title: "Lighting & Infrastructure", desc: "Street light coverage analysis")
            dataRow(icon: "text.bubble.fill", title: "User-Reported Incidents", desc: "Community safety intelligence")
            dataRow(icon: "figure.walk", title: "Mobility Patterns", desc: "Movement and route analytics")
        }
    }
    
    private func dataRow(icon: String, title: String, desc: String) -> some View {
        HStack(spacing: AEGISSpacing.md) {
            Image(systemName: icon).font(.system(size: 14)).foregroundColor(AEGISColors.accentBlue)
                .frame(width: 32, height: 32).background(AEGISColors.accentBlue.opacity(0.1)).cornerRadius(AEGISRadius.medium)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 13, weight: .semibold)).foregroundColor(.white)
                Text(desc).font(.system(size: 11)).foregroundColor(AEGISColors.textTertiary)
            }
            Spacer()
        }.padding(AEGISSpacing.md).background(AEGISColors.cardBackground).cornerRadius(AEGISRadius.medium)
        .overlay(RoundedRectangle(cornerRadius: AEGISRadius.medium).stroke(AEGISColors.cardBorder, lineWidth: 1))
    }
}
