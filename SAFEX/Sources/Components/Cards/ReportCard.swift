// SAFEX Report Card
// Incident report card for the reporting view

import SwiftUI

/// Report card displaying an incident report with metadata
struct ReportCard: View {
    let report: IncidentReport
    
    var body: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            HStack(alignment: .top, spacing: AEGISSpacing.md) {
                // Category icon
                ZStack {
                    RoundedRectangle(cornerRadius: AEGISRadius.small)
                        .fill(Color(hex: report.iconColor).opacity(0.15))
                        .frame(width: 42, height: 42)
                    
                    Image(systemName: report.icon)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color(hex: report.iconColor))
                }
                
                VStack(alignment: .leading, spacing: AEGISSpacing.xs) {
                    HStack {
                        Text(report.title)
                            .font(AEGISFonts.headline())
                            .foregroundColor(.white)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        // Time badge or category label
                        if report.category == .crimeTrend {
                            Text("DATA TREND")
                                .font(.system(size: 10, weight: .bold))
                                .tracking(0.5)
                                .foregroundColor(AEGISColors.textSecondary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(AEGISColors.cardBackgroundLight)
                                .cornerRadius(4)
                        } else {
                            Text(report.timeAgo.uppercased())
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundColor(AEGISColors.textSecondary)
                        }
                    }
                    
                    Text(report.description)
                        .font(AEGISFonts.caption())
                        .foregroundColor(AEGISColors.textSecondary)
                        .lineLimit(2)
                        .italic(report.category == .crimeTrend)
                    
                    // Location and interaction metadata
                    HStack(spacing: AEGISSpacing.md) {
                        if !report.location.isEmpty {
                            HStack(spacing: 4) {
                                Image(systemName: report.category == .crimeTrend ? "building.columns.fill" : "mappin.circle.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(AEGISColors.textTertiary)
                                
                                Text(report.location)
                                    .font(AEGISFonts.caption2())
                                    .foregroundColor(AEGISColors.textTertiary)
                            }
                        }
                        
                        if report.confirmations > 0 {
                            HStack(spacing: 4) {
                                Image(systemName: "hand.thumbsup.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(AEGISColors.textTertiary)
                                
                                Text("\(report.confirmations) confirmed")
                                    .font(AEGISFonts.caption2())
                                    .foregroundColor(AEGISColors.textTertiary)
                            }
                        }
                        
                        if report.comments > 0 {
                            HStack(spacing: 4) {
                                Image(systemName: "message.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(AEGISColors.textTertiary)
                                
                                Text("\(report.comments) comments")
                                    .font(AEGISFonts.caption2())
                                    .foregroundColor(AEGISColors.textTertiary)
                            }
                        }
                    }
                    .padding(.top, AEGISSpacing.xs)
                }
            }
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
