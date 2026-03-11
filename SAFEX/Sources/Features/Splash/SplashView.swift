// SAFEX Splash Screen
// Animated splash screen with branding

import SwiftUI

struct SplashView: View {
    @State private var isAnimating = false
    @State private var showTagline = false
    @State private var isComplete = false
    let onComplete: () -> Void
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [
                    AEGISColors.backgroundPrimary,
                    Color(hex: "0D1525"),
                    AEGISColors.backgroundPrimary
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: AEGISSpacing.xl) {
                // Shield icon
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(AEGISColors.accentBlue.opacity(0.1))
                        .frame(width: 120, height: 120)
                        .scaleEffect(isAnimating ? 1.3 : 0.8)
                        .opacity(isAnimating ? 0.0 : 0.5)
                    
                    // Shield icon
                    Image(systemName: "shield.checkered")
                        .font(.system(size: 64, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [AEGISColors.accentBlue, AEGISColors.accentBlueBright],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .scaleEffect(isAnimating ? 1.0 : 0.5)
                        .opacity(isAnimating ? 1.0 : 0.0)
                }
                
                // App name
                VStack(spacing: AEGISSpacing.sm) {
                    Text("SAFEX")
                        .font(.system(size: 36, weight: .bold))
                        .tracking(4)
                        .foregroundColor(.white)
                        .opacity(isAnimating ? 1.0 : 0.0)
                    
                    if showTagline {
                        Text("Multi-AI Predictive Safety System")
                            .font(AEGISFonts.subheadline())
                            .foregroundColor(AEGISColors.textSecondary)
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                isAnimating = true
            }
            
            withAnimation(.easeOut(duration: 0.5).delay(0.5)) {
                showTagline = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                withAnimation {
                    onComplete()
                }
            }
        }
    }
}
