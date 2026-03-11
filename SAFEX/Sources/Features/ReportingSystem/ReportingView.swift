// SAFEX Reporting View
// Community reporting and safety feed matching Image 4 design

import SwiftUI
import MapKit

// MARK: - Reporting ViewModel

class ReportingViewModel: ObservableObject {
    @Published var selectedTab: ReportTab = .localFeed
    @Published var selectedFilter: ReportFilter = .all
    @Published var showReportSheet: Bool = false
    
    // Report form fields
    @Published var reportTitle: String = ""
    @Published var reportDescription: String = ""
    @Published var reportCategory: IncidentCategory = .other
    
    enum ReportTab: String, CaseIterable {
        case localFeed = "Local Feed"
        case safetyMap = "Safety Map"
    }
}

// MARK: - Reporting View

struct ReportingView: View {
    @StateObject private var viewModel = ReportingViewModel()
    @EnvironmentObject var reportingService: ReportingService
    @EnvironmentObject var locationService: LocationService
    
    @State private var position: MapCameraPosition = .region(MKCoordinateRegion(
        center: AppConstants.defaultLocation,
        span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03)
    ))
    
    var body: some View {
        NavigationStack {
            ZStack {
                AEGISColors.backgroundPrimary.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: AEGISSpacing.xl) {
                        // Header
                        headerView
                        
                        // Tab selector
                        tabSelector
                        
                        if viewModel.selectedTab == .localFeed {
                            localFeedContent
                        } else {
                            safetyMapContent
                        }
                        
                        Spacer().frame(height: 80)
                    }
                    .padding(.horizontal, AEGISSpacing.lg)
                }
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $viewModel.showReportSheet) {
                ReportIncidentView()
                    .environmentObject(reportingService)
                    .environmentObject(locationService)
            }
        }
    }
    
    // MARK: - Header
    
    private var headerView: some View {
        HStack {
            HStack(spacing: AEGISSpacing.sm) {
                Image(systemName: "shield.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AEGISColors.accentBlue)
                
                Text("SAFEX Safety")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            Button(action: {}) {
                Image(systemName: "bell.fill")
                    .font(.system(size: 16))
                    .foregroundColor(AEGISColors.textSecondary)
                    .frame(width: 36, height: 36)
                    .background(AEGISColors.cardBackground)
                    .cornerRadius(18)
            }
        }
        .padding(.top, AEGISSpacing.sm)
    }
    
    // MARK: - Tab Selector
    
    private var tabSelector: some View {
        HStack(spacing: AEGISSpacing.xxl) {
            ForEach(ReportingViewModel.ReportTab.allCases, id: \.self) { tab in
                Button(action: {
                    withAnimation { viewModel.selectedTab = tab }
                }) {
                    VStack(spacing: 6) {
                        Text(tab.rawValue)
                            .font(.system(size: 15, weight: viewModel.selectedTab == tab ? .semibold : .regular))
                            .foregroundColor(viewModel.selectedTab == tab ? AEGISColors.accentBlue : AEGISColors.textSecondary)
                        
                        Rectangle()
                            .fill(viewModel.selectedTab == tab ? AEGISColors.accentBlue : Color.clear)
                            .frame(height: 2)
                    }
                }
            }
            
            Spacer()
        }
    }
    
    // MARK: - Local Feed Content
    
    private var localFeedContent: some View {
        VStack(spacing: AEGISSpacing.lg) {
            // Report Incident Button
            Button(action: { viewModel.showReportSheet = true }) {
                HStack(spacing: AEGISSpacing.sm) {
                    Image(systemName: "bell.badge.fill")
                        .font(.system(size: 16, weight: .semibold))
                    
                    Text("Report Incident")
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    LinearGradient(
                        colors: [AEGISColors.accentBlue, AEGISColors.accentBlueDark],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(AEGISRadius.large)
            }
            
            // Mini map
            ZStack(alignment: .bottomLeading) {
                Map(position: $position)
                    .frame(height: 140)
                    .cornerRadius(AEGISRadius.large)
                    .allowsHitTesting(false)
                    .colorScheme(.dark)
                
                // Expand button
                VStack {
                    HStack {
                        Spacer()
                        Button(action: {
                            viewModel.selectedTab = .safetyMap
                        }) {
                            Image(systemName: "arrow.up.left.and.arrow.down.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 28, height: 28)
                                .background(AEGISColors.cardBackground.opacity(0.8))
                                .cornerRadius(6)
                        }
                        .padding(AEGISSpacing.sm)
                    }
                    Spacer()
                }
                
                // Risk zones label
                HStack(spacing: 6) {
                    Circle()
                        .fill(AEGISColors.warningOrange)
                        .frame(width: 8, height: 8)
                    
                    Text("\(reportingService.highRiskZoneCount) High-risk zones detected near you")
                        .font(AEGISFonts.caption())
                        .foregroundColor(AEGISColors.textSecondary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .background(AEGISColors.cardBackground.opacity(0.85))
                .cornerRadius(AEGISRadius.small)
                .padding(AEGISSpacing.sm)
            }
            
            // Filter chips
            filterChips
            
            // Reports section header
            HStack {
                Text("Recent Reports")
                    .font(AEGISFonts.title3())
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("LIVE UPDATES")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(0.5)
                    .foregroundColor(AEGISColors.successGreen)
            }
            
            // Report cards
            ForEach(reportingService.filteredReports) { report in
                ReportCard(report: report)
            }
        }
    }
    
    // MARK: - Filter Chips
    
    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AEGISSpacing.sm) {
                ForEach(ReportFilter.allCases, id: \.self) { filter in
                    Button(action: {
                        withAnimation { reportingService.selectedFilter = filter }
                    }) {
                        HStack(spacing: 6) {
                            Image(systemName: filter.icon)
                                .font(.system(size: 12, weight: .semibold))
                            
                            Text(filter.rawValue)
                                .font(.system(size: 13, weight: .semibold))
                        }
                        .foregroundColor(reportingService.selectedFilter == filter ? .white : AEGISColors.textSecondary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                        .background(
                            reportingService.selectedFilter == filter
                            ? AEGISColors.accentBlue
                            : AEGISColors.cardBackground
                        )
                        .cornerRadius(AEGISRadius.pill)
                        .overlay(
                            RoundedRectangle(cornerRadius: AEGISRadius.pill)
                                .stroke(
                                    reportingService.selectedFilter == filter
                                    ? Color.clear
                                    : AEGISColors.cardBorder,
                                    lineWidth: 1
                                )
                        )
                    }
                }
            }
        }
    }
    
    // MARK: - Safety Map Content
    
    private var safetyMapContent: some View {
        VStack(spacing: AEGISSpacing.lg) {
            Map(position: $position)
                .frame(height: 500)
                .cornerRadius(AEGISRadius.large)
                .colorScheme(.dark)
        }
    }
}

// MARK: - Report Incident View

struct ReportIncidentView: View {
    @EnvironmentObject var reportingService: ReportingService
    @EnvironmentObject var locationService: LocationService
    @Environment(\.dismiss) var dismiss
    
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var selectedCategory: IncidentCategory = .other
    
    var body: some View {
        ZStack {
            AEGISColors.backgroundPrimary.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: AEGISSpacing.xxl) {
                    // Header
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(AEGISColors.textSecondary)
                                .frame(width: 36, height: 36)
                                .background(AEGISColors.cardBackground)
                                .cornerRadius(18)
                        }
                        
                        Spacer()
                        
                        Text("Report Incident")
                            .font(AEGISFonts.headline())
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Color.clear.frame(width: 36, height: 36)
                    }
                    .padding(.top, AEGISSpacing.lg)
                    
                    // Category selector
                    VStack(alignment: .leading, spacing: AEGISSpacing.sm) {
                        Text("Category")
                            .font(AEGISFonts.caption())
                            .foregroundColor(AEGISColors.textSecondary)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AEGISSpacing.sm) {
                            ForEach(IncidentCategory.allCases, id: \.self) { category in
                                Button(action: { selectedCategory = category }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: category.icon)
                                            .font(.system(size: 12))
                                        Text(category.rawValue)
                                            .font(AEGISFonts.caption())
                                    }
                                    .foregroundColor(selectedCategory == category ? .white : AEGISColors.textSecondary)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(selectedCategory == category ? AEGISColors.accentBlue : AEGISColors.cardBackground)
                                    .cornerRadius(AEGISRadius.medium)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: AEGISRadius.medium)
                                            .stroke(selectedCategory == category ? Color.clear : AEGISColors.cardBorder, lineWidth: 1)
                                    )
                                }
                            }
                        }
                    }
                    
                    // Title
                    AuthTextField(label: "Title", icon: "text.cursor", text: $title, placeholder: "Brief description of incident")
                    
                    // Description
                    VStack(alignment: .leading, spacing: AEGISSpacing.sm) {
                        Text("Details")
                            .font(AEGISFonts.caption())
                            .foregroundColor(AEGISColors.textSecondary)
                        
                        TextEditor(text: $description)
                            .foregroundColor(.white)
                            .frame(height: 120)
                            .scrollContentBackground(.hidden)
                            .padding(AEGISSpacing.md)
                            .background(AEGISColors.cardBackground)
                            .cornerRadius(AEGISRadius.medium)
                            .overlay(
                                RoundedRectangle(cornerRadius: AEGISRadius.medium)
                                    .stroke(AEGISColors.cardBorder, lineWidth: 1)
                            )
                    }
                    
                    // Submit
                    PrimaryActionButton(
                        title: "Submit Report",
                        icon: "paperplane.fill",
                        isLoading: reportingService.isSubmitting
                    ) {
                        let report = IncidentReport(
                            title: title,
                            description: description,
                            category: selectedCategory,
                            location: locationService.currentCity,
                            coordinate: locationService.coordinate,
                            timestamp: Date(),
                            confirmations: 0,
                            comments: 0,
                            isVerified: false
                        )
                        reportingService.submitReport(report)
                        dismiss()
                    }
                }
                .padding(.horizontal, AEGISSpacing.lg)
            }
        }
    }
}
