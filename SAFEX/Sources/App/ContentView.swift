// SAFEX Content View
// Root view handling auth state → splash → login → main tabs
// Includes invisible panic trigger (shake detection) per thesis Section 4.3

import SwiftUI
import UIKit

// MARK: - Shake Detection Window

class ShakeDetectingWindow: UIWindow {
    var onShake: (() -> Void)?
    
    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            onShake?()
        }
    }
}

// MARK: - Shake Detection View

struct ShakeDetectorView: UIViewControllerRepresentable {
    let onShake: () -> Void
    
    func makeUIViewController(context: Context) -> ShakeDetectorViewController {
        let vc = ShakeDetectorViewController()
        vc.onShake = onShake
        return vc
    }
    
    func updateUIViewController(_ uiViewController: ShakeDetectorViewController, context: Context) {}
}

class ShakeDetectorViewController: UIViewController {
    var onShake: (() -> Void)?
    
    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            onShake?()
        }
    }
    
    override var canBecomeFirstResponder: Bool { true }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        becomeFirstResponder()
    }
}

// MARK: - Content View

struct ContentView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var emergencyService: EmergencyService
    @EnvironmentObject var locationService: LocationService
    
    @State private var showShakeSOS = false
    
    var body: some View {
        ZStack {
            AEGISColors.backgroundPrimary.ignoresSafeArea()
            
            if authViewModel.showSplash {
                SplashView {
                    authViewModel.completeSplash()
                }
                .transition(.opacity)
            } else if authViewModel.isAuthenticated {
                MainTabView()
                    .transition(.opacity)
            } else {
                LoginView()
                    .transition(.opacity)
            }
            
            // Invisible shake detector — always active
            ShakeDetectorView {
                if !emergencyService.isEmergencyActive {
                    showShakeSOS = true
                    // Haptic feedback
                    let generator = UINotificationFeedbackGenerator()
                    generator.notificationOccurred(.warning)
                }
            }
            .frame(width: 0, height: 0)
            
            // Autonomous Warning Overlay
            if emergencyService.autonomousState == .warning {
                AutonomousWarningOverlay()
                    .environmentObject(emergencyService)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: authViewModel.showSplash)
        .animation(.easeInOut(duration: 0.3), value: authViewModel.isAuthenticated)
        .fullScreenCover(isPresented: $showShakeSOS) {
            InvisibleSOSView()
                .environmentObject(emergencyService)
                .environmentObject(locationService)
        }
    }
}

// MARK: - Invisible SOS View (Triggered by Shake)

struct InvisibleSOSView: View {
    @EnvironmentObject var emergencyService: EmergencyService
    @EnvironmentObject var locationService: LocationService
    @Environment(\.dismiss) var dismiss
    
    @State private var countdownActive = false
    @State private var countdown: Int = 5
    @State private var timer: Timer?
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            AEGISColors.backgroundPrimary.ignoresSafeArea()
            
            VStack(spacing: AEGISSpacing.xl) {
                Spacer()
                
                // Shake icon
                ZStack {
                    Circle()
                        .fill(AEGISColors.dangerRed.opacity(0.12))
                        .frame(width: 140, height: 140)
                        .scaleEffect(pulseScale)
                        .animation(.easeInOut(duration: 1).repeatForever(autoreverses: true), value: pulseScale)
                    
                    Image(systemName: "iphone.radiowaves.left.and.right")
                        .font(.system(size: 48, weight: .semibold))
                        .foregroundColor(AEGISColors.dangerRed)
                }
                .onAppear { pulseScale = 1.15 }
                
                Text("Invisible SOS Triggered")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                
                Text("Emergency alert will be sent in")
                    .font(AEGISFonts.subheadline())
                    .foregroundColor(AEGISColors.textSecondary)
                
                // Countdown
                Text("\(countdown)")
                    .font(.system(size: 64, weight: .bold))
                    .foregroundColor(AEGISColors.dangerRed)
                
                Text("seconds")
                    .font(AEGISFonts.caption())
                    .foregroundColor(AEGISColors.textTertiary)
                
                Spacer()
                
                // Cancel button
                Button(action: {
                    timer?.invalidate()
                    dismiss()
                }) {
                    Text("Cancel")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity).frame(height: 52)
                        .background(AEGISColors.cardBackground)
                        .cornerRadius(AEGISRadius.large)
                        .overlay(RoundedRectangle(cornerRadius: AEGISRadius.large).stroke(AEGISColors.cardBorder, lineWidth: 1))
                }
                .padding(.horizontal, AEGISSpacing.xl)
                .padding(.bottom, AEGISSpacing.xl)
            }
        }
        .onAppear {
            countdown = 5
            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                if countdown > 1 {
                    countdown -= 1
                } else {
                    timer?.invalidate()
                    emergencyService.triggerSOS(location: locationService.coordinate)
                    dismiss()
                }
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
}

// MARK: - Autonomous Warning Overlay

struct AutonomousWarningOverlay: View {
    @EnvironmentObject var emergencyService: EmergencyService
    
    var body: some View {
        VStack {
            Spacer()
            
            VStack(spacing: AEGISSpacing.lg) {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(AEGISColors.warningOrange)
                    
                    Text("Safety Anomaly Detected")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                }
                
                Text("We detected an unusual route deviation or impact. Are you safe?")
                    .font(AEGISFonts.body())
                    .foregroundColor(AEGISColors.textSecondary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                HStack(spacing: AEGISSpacing.md) {
                    // Safe Button
                    Button(action: {
                        emergencyService.autonomousWorkflow.userConfirmedSafe()
                    }) {
                        Text("I am Safe")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity).frame(height: 52)
                            .background(AEGISColors.cardBackground)
                            .cornerRadius(AEGISRadius.large)
                            .overlay(RoundedRectangle(cornerRadius: AEGISRadius.large).stroke(AEGISColors.cardBorder, lineWidth: 1))
                    }
                    
                    // Trigger SOS
                    Button(action: {
                        // Escalate immediately
                        emergencyService.activateEmergency(location: nil)
                    }) {
                        Text("Send SOS")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity).frame(height: 52)
                            .background(AEGISColors.dangerRed)
                            .cornerRadius(AEGISRadius.large)
                    }
                }
            }
            .padding(AEGISSpacing.xl)
            .background(AEGISColors.cardBackground)
            .cornerRadius(AEGISRadius.large)
            .shadow(color: .black.opacity(0.3), radius: 20)
            .padding(.horizontal, AEGISSpacing.md)
            .padding(.bottom, AEGISSpacing.xl)
        }
        .ignoresSafeArea(.all, edges: .bottom)
        .background(Color.black.opacity(0.4).ignoresSafeArea())
    }
}
