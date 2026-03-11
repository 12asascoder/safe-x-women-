// SAFEX Home Dashboard View
// Main dashboard with links to all thesis features

import SwiftUI
import MapKit

// MARK: - Home Dashboard ViewModel

@MainActor
class HomeDashboardViewModel: ObservableObject {
    @Published var safetyScore: Double = 3.5
    @Published var riskLevel: RiskLevel = .moderate
    @Published var environmentalStatus: String = "Stable"
    @Published var aiDescription: String = "AI monitors show no immediate threats in your vicinity."
    @Published var isVoiceGuardEnabled: Bool = false
    @Published var showEmergency: Bool = false
    
    func updateFromPrediction(_ prediction: SafetyPrediction) {
        safetyScore = prediction.score
        riskLevel = prediction.riskLevel
        environmentalStatus = prediction.riskLevel.statusText
        aiDescription = prediction.description
    }
}

// MARK: - Home Dashboard View

struct HomeDashboardView: View {
    @StateObject private var viewModel = HomeDashboardViewModel()
    @EnvironmentObject var emergencyService: EmergencyService
    @EnvironmentObject var safetyPredictionService: SafetyPredictionService
    @EnvironmentObject var locationService: LocationService
    @EnvironmentObject var distressDetectionService: DistressDetectionService
    
    @State private var showDistressAlert = false
    @State private var showVoiceGuard = false
    @State private var showEvidenceLocker = false
    @State private var showGuardianNetwork = false
    @State private var showTripSharing = false
    @State private var showAIAnalysis = false
    @State private var cardsAppeared = false
    
    @State private var mapRegion = MKCoordinateRegion(
        center: AppConstants.defaultLocation,
        span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
    )
    
    var body: some View {
        NavigationStack {
            ZStack {
                AEGISColors.backgroundPrimary.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: AEGISSpacing.xl) {
                        headerView
                        
                        // Safety Score — tappable for AI Analysis
                        Button(action: { showAIAnalysis = true }) {
                            SafetyScoreCard(
                                score: viewModel.safetyScore,
                                riskLevel: viewModel.riskLevel,
                                description: viewModel.aiDescription,
                                environmentalStatus: viewModel.environmentalStatus
                            )
                        }
                        .opacity(cardsAppeared ? 1 : 0)
                        .offset(y: cardsAppeared ? 0 : 30)
                        .animation(.easeOut(duration: 0.5).delay(0.1), value: cardsAppeared)
                        
                        // Safe Zone Heatmap
                        safeZoneHeatmapSection
                            .opacity(cardsAppeared ? 1 : 0)
                            .offset(y: cardsAppeared ? 0 : 30)
                            .animation(.easeOut(duration: 0.5).delay(0.2), value: cardsAppeared)
                        
                        // AI Features Grid
                        aiFeaturesGrid
                            .opacity(cardsAppeared ? 1 : 0)
                            .offset(y: cardsAppeared ? 0 : 30)
                            .animation(.easeOut(duration: 0.5).delay(0.3), value: cardsAppeared)
                        
                        // Quick Actions
                        quickActionsSection
                            .opacity(cardsAppeared ? 1 : 0)
                            .offset(y: cardsAppeared ? 0 : 30)
                            .animation(.easeOut(duration: 0.5).delay(0.4), value: cardsAppeared)
                        
                        Spacer().frame(height: 80)
                    }
                    .padding(.horizontal, AEGISSpacing.lg)
                }
            }
            .navigationBarHidden(true)
            .fullScreenCover(isPresented: $showDistressAlert) {
                DistressAlertView()
                    .environmentObject(emergencyService)
                    .environmentObject(locationService)
            }
            .sheet(isPresented: $showVoiceGuard) {
                VoiceGuardView()
                    .environmentObject(distressDetectionService)
                    .environmentObject(emergencyService)
                    .environmentObject(locationService)
            }
            .sheet(isPresented: $showEvidenceLocker) {
                EvidenceLockerView().environmentObject(emergencyService)
            }
            .sheet(isPresented: $showGuardianNetwork) {
                GuardianNetworkView().environmentObject(emergencyService)
            }
            .sheet(isPresented: $showTripSharing) {
                TripSharingView()
                    .environmentObject(locationService)
                    .environmentObject(emergencyService)
            }
            .sheet(isPresented: $showAIAnalysis) {
                AIAnalysisView().environmentObject(safetyPredictionService)
            }
            .onAppear {
                viewModel.updateFromPrediction(safetyPredictionService.currentPrediction)
                withAnimation { cardsAppeared = true }
            }
        }
    }
    
    // MARK: - Header
    
    private var headerView: some View {
        HStack {
            HStack(spacing: AEGISSpacing.sm) {
                Image(systemName: "shield.checkered")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(AEGISColors.accentBlue)
                
                Text("SAFEX")
                    .font(.system(size: 20, weight: .bold))
                    .tracking(1)
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            Button(action: {}) {
                ZStack {
                    Circle()
                        .fill(AEGISColors.cardBackground)
                        .frame(width: 40, height: 40)
                    Image(systemName: "bell.fill")
                        .font(.system(size: 16))
                        .foregroundColor(AEGISColors.textSecondary)
                    Circle()
                        .fill(AEGISColors.dangerRed)
                        .frame(width: 8, height: 8)
                        .offset(x: 8, y: -8)
                }
            }
        }
        .padding(.top, AEGISSpacing.sm)
    }
    
    // MARK: - Safe Zone Heatmap
    
    private var safeZoneHeatmapSection: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            HStack {
                Text("Safe Zone Heatmap")
                    .font(AEGISFonts.title3())
                    .foregroundColor(.white)
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(AEGISColors.accentBlue)
                    Text(locationService.currentCity)
                        .font(AEGISFonts.caption())
                        .foregroundColor(AEGISColors.accentBlue)
                }
            }
            
            ZStack(alignment: .bottomTrailing) {
                Map(initialPosition: .region(mapRegion))
                    .frame(height: 180)
                    .cornerRadius(AEGISRadius.large)
                    .allowsHitTesting(false)
                    .colorScheme(.dark)
                
                HeatmapAnnotation(riskLevel: .low, size: 80)
                    .position(x: 180, y: 90)
                
                HStack(spacing: 4) {
                    Circle().fill(AEGISColors.liveGreen).frame(width: 6, height: 6)
                    Text("Live Updates Active")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(AEGISColors.textSecondary)
                }
                .padding(.horizontal, 10).padding(.vertical, 6)
                .background(AEGISColors.cardBackground.opacity(0.9))
                .cornerRadius(AEGISRadius.small)
                .padding(AEGISSpacing.sm)
            }
        }
    }
    
    // MARK: - AI Features Grid
    
    private var aiFeaturesGrid: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            Text("AI Safety Modules")
                .font(AEGISFonts.title3())
                .foregroundColor(.white)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AEGISSpacing.md) {
                AIFeatureCard(icon: "brain", title: "Risk Prediction", subtitle: "Multi-factor AI", color: AEGISColors.accentBlue) {
                    showAIAnalysis = true
                }
                
                AIFeatureCard(icon: "mic.fill", title: "Voice Guard", subtitle: "Distress Detection", color: AEGISColors.successGreen) {
                    showVoiceGuard = true
                }
                
                AIFeatureCard(icon: "lock.shield.fill", title: "Evidence Locker", subtitle: "AES-256 Encrypted", color: AEGISColors.warningOrange) {
                    showEvidenceLocker = true
                }
                
                AIFeatureCard(icon: "person.3.fill", title: "Guardian Network", subtitle: "Emergency Response", color: Color(hex: "A855F7")) {
                    showGuardianNetwork = true
                }
            }
        }
    }
    
    // MARK: - Quick Actions
    
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            Text("Quick Actions")
                .font(AEGISFonts.title3())
                .foregroundColor(.white)
            
            SOSButton {
                emergencyService.triggerSOS(location: locationService.coordinate)
                showDistressAlert = true
            }
            
            QuickActionCard(
                title: "Order Uber",
                subtitle: "Pre-filled safe ride home",
                icon: "car.fill",
                iconColor: AEGISColors.accentBlue
            ) {
                ExternalAppIntegrationService.orderUber()
            }
            
            QuickActionCard(
                title: "Call Emergency",
                subtitle: "Dial local police/medical",
                icon: "phone.fill",
                iconColor: AEGISColors.dangerRed
            ) {
                ExternalAppIntegrationService.dialEmergency()
            }
            
            SecondaryActionButton(
                title: "Share Live Trip",
                subtitle: "Allow friends to track your arrival",
                icon: "location.circle.fill"
            ) {
                showTripSharing = true
            }
            
            ToggleActionCard(
                title: "Voice Guard",
                subtitle: "AI monitoring via audio cues",
                icon: "mic.fill",
                isOn: $viewModel.isVoiceGuardEnabled
            )
            .onChange(of: viewModel.isVoiceGuardEnabled) { _, newValue in
                if newValue { distressDetectionService.startMonitoring() }
                else { distressDetectionService.stopMonitoring() }
            }
            
            // Invisible Panic Hint
            HStack(spacing: AEGISSpacing.sm) {
                Image(systemName: "iphone.radiowaves.left.and.right")
                    .font(.system(size: 14))
                    .foregroundColor(AEGISColors.warningOrange)
                Text("Shake your phone to trigger invisible SOS")
                    .font(.system(size: 12))
                    .foregroundColor(AEGISColors.textTertiary)
            }
            .frame(maxWidth: .infinity)
            .padding(AEGISSpacing.md)
            .background(AEGISColors.warningOrange.opacity(0.06))
            .cornerRadius(AEGISRadius.medium)
            .overlay(RoundedRectangle(cornerRadius: AEGISRadius.medium).stroke(AEGISColors.warningOrange.opacity(0.2), lineWidth: 1))
        }
    }
}

// MARK: - AI Feature Card

struct AIFeatureCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: AEGISSpacing.sm) {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundColor(color)
                
                Text(title)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.system(size: 10))
                    .foregroundColor(AEGISColors.textTertiary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 100)
            .background(AEGISColors.cardBackground)
            .cornerRadius(AEGISRadius.large)
            .overlay(
                RoundedRectangle(cornerRadius: AEGISRadius.large)
                    .stroke(color.opacity(0.2), lineWidth: 1)
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .onLongPressGesture(minimumDuration: .infinity, pressing: { pressing in
            withAnimation(.easeInOut(duration: 0.15)) { isPressed = pressing }
        }, perform: {})
    }
}
