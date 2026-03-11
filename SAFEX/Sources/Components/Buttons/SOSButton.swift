// SAFEX SOS Button
// Red emergency SOS button component

import SwiftUI

/// Red SOS emergency button matching the design
struct SOSButton: View {
    let action: () -> Void
    @State private var isPressed: Bool = false
    @State private var pulseAnimation: Bool = false
    
    var body: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.1)) {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPressed = false
                action()
            }
        }) {
            HStack(spacing: AEGISSpacing.md) {
                // SOS Badge
                Text("SOS")
                    .font(.system(size: 14, weight: .black))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.white.opacity(0.25))
                    )
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Emergency SOS")
                        .font(AEGISFonts.headline())
                        .foregroundColor(.white)
                    
                    Text("Instantly alert emergency contacts")
                        .font(AEGISFonts.caption())
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white.opacity(0.8))
            }
            .padding(AEGISSpacing.lg)
            .background(
                LinearGradient(
                    colors: [AEGISColors.sosRedGradientStart, AEGISColors.sosRedGradientEnd],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(AEGISRadius.large)
            .shadow(color: AEGISShadows.danger, radius: isPressed ? 5 : 10, x: 0, y: 4)
            .scaleEffect(isPressed ? 0.97 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                pulseAnimation = true
            }
        }
    }
}
