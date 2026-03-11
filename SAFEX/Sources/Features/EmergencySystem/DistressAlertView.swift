// SAFEX Distress Alert View
// Emergency distress screen matching Image 3 design

import SwiftUI
import MapKit

struct DistressAlertView: View {
    @EnvironmentObject var emergencyService: EmergencyService
    @EnvironmentObject var locationService: LocationService
    @Environment(\.dismiss) var dismiss
    
    @State private var pulseAnimation = false
    @State private var position: MapCameraPosition = .region(MKCoordinateRegion(
        center: AppConstants.defaultLocation,
        span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
    ))
    
    var body: some View {
        ZStack {
            AEGISColors.backgroundPrimary.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: AEGISSpacing.xl) {
                    // Header
                    headerView
                    
                    // Alert icon
                    alertIcon
                    
                    // Title
                    titleSection
                    
                    // Status cards
                    statusSection
                    
                    // Map preview
                    mapPreview
                    
                    // Cancel button
                    cancelSection
                    
                    Spacer().frame(height: AEGISSpacing.xxl)
                }
                .padding(.horizontal, AEGISSpacing.lg)
            }
        }
        .onAppear {
            if !emergencyService.isEmergencyActive {
                emergencyService.activateEmergency(location: locationService.coordinate)
            }
        }
    }
    
    // MARK: - Header
    
    private var headerView: some View {
        HStack {
            HStack(spacing: AEGISSpacing.sm) {
                Image(systemName: "shield.checkered")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AEGISColors.accentBlue)
                
                Text("SAFEX")
                    .font(.system(size: 16, weight: .bold))
                    .tracking(0.5)
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            Button(action: {}) {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 16))
                    .foregroundColor(AEGISColors.textSecondary)
                    .frame(width: 36, height: 36)
                    .background(AEGISColors.cardBackground)
                    .cornerRadius(18)
            }
        }
        .padding(.top, AEGISSpacing.sm)
    }
    
    // MARK: - Alert Icon
    
    private var alertIcon: some View {
        ZStack {
            // Outer pulse
            Circle()
                .fill(AEGISColors.dangerRed.opacity(0.15))
                .frame(width: 140, height: 140)
                .scaleEffect(pulseAnimation ? 1.2 : 1.0)
                .opacity(pulseAnimation ? 0.0 : 0.5)
            
            // Middle ring
            Circle()
                .fill(AEGISColors.dangerRed.opacity(0.25))
                .frame(width: 110, height: 110)
            
            // Inner circle
            Circle()
                .fill(
                    LinearGradient(
                        colors: [AEGISColors.dangerRed, AEGISColors.dangerRedDark],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 80, height: 80)
                .shadow(color: AEGISColors.dangerRed.opacity(0.5), radius: 15)
            
            // Warning icon
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 36, weight: .bold))
                .foregroundColor(.white)
        }
        .padding(.top, AEGISSpacing.xl)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: false)) {
                pulseAnimation = true
            }
        }
    }
    
    // MARK: - Title
    
    private var titleSection: some View {
        VStack(spacing: AEGISSpacing.sm) {
            Text("Distress Signal\nDetected")
                .font(AEGISFonts.title())
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
            
            Text("PROCEDURES ACTIVE")
                .font(.system(size: 14, weight: .bold))
                .tracking(2)
                .foregroundColor(AEGISColors.successGreen)
        }
    }
    
    // MARK: - Status Section
    
    private var statusSection: some View {
        VStack(spacing: AEGISSpacing.md) {
            // Audio Recording
            StatusRow(
                icon: "mic.fill",
                iconColor: AEGISColors.accentBlue,
                title: "Audio Recording",
                subtitle: "Uploading secure cloud backup",
                badge: emergencyService.isRecording ? .recording : nil,
                isActive: emergencyService.isRecording
            )
            
            // Location Shared
            StatusRow(
                icon: "location.circle.fill",
                iconColor: AEGISColors.accentBlue,
                title: "Location Shared",
                subtitle: "Sent to \(emergencyService.emergencyContacts.count) Emergency Contacts",
                isActive: emergencyService.isLocationShared
            )
            
            // Emergency Services
            StatusRow(
                icon: "cross.circle.fill",
                iconColor: AEGISColors.successGreen,
                title: "Emergency Services",
                subtitle: "Police & Medical dispatched",
                badge: emergencyService.isServicesDispatched ? .eta(emergencyService.emergencyETA) : nil,
                isActive: emergencyService.isServicesDispatched
            )
        }
    }
    
    // MARK: - Map Preview
    
    private var mapPreview: some View {
        ZStack(alignment: .bottomLeading) {
            Map(position: $position)
                .frame(height: 120)
                .cornerRadius(AEGISRadius.large)
                .allowsHitTesting(false)
                .colorScheme(.dark)
            
            HStack(spacing: 6) {
                Image(systemName: "mappin.circle.fill")
                    .font(.system(size: 12))
                    .foregroundColor(AEGISColors.dangerRed)
                
                Text("Your current location is being tracked")
                    .font(AEGISFonts.caption())
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(AEGISColors.cardBackground.opacity(0.85))
            .cornerRadius(AEGISRadius.small)
            .padding(AEGISSpacing.sm)
        }
    }
    
    // MARK: - Cancel Section
    
    private var cancelSection: some View {
        VStack(spacing: AEGISSpacing.md) {
            Button(action: {
                emergencyService.cancelEmergency()
                dismiss()
            }) {
                HStack(spacing: AEGISSpacing.md) {
                    Text("I am Safe - Cancel Alert")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                    
                    // Countdown badge
                    Text("\(emergencyService.countdownSeconds)s")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 36, height: 36)
                        .background(AEGISColors.cardBackgroundLight)
                        .cornerRadius(18)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(AEGISColors.cardBackground)
                .cornerRadius(AEGISRadius.large)
                .overlay(
                    RoundedRectangle(cornerRadius: AEGISRadius.large)
                        .stroke(AEGISColors.cardBorder, lineWidth: 1)
                )
            }
            
            Text("Canceling will notify your contacts and\nemergency services that the situation is\nresolved. Verification required.")
                .font(AEGISFonts.caption())
                .foregroundColor(AEGISColors.textTertiary)
                .multilineTextAlignment(.center)
        }
    }
}
