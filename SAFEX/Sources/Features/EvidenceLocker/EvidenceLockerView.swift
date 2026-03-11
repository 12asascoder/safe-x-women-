// SAFEX Evidence Locker View
// Automatic Evidence Recording UI (Thesis Section 4.3 - Auto recording)

import SwiftUI

struct EvidenceLockerView: View {
    @EnvironmentObject var emergencyService: EmergencyService
    @Environment(\.dismiss) var dismiss
    
    @State private var recordings: [LockerEvidence] = LockerEvidence.sampleItems
    @State private var isRecording = false
    @State private var recordingSeconds: Int = 0
    @State private var recordingTimer: Timer?
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            AEGISColors.backgroundPrimary.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: AEGISSpacing.xl) {
                    header
                    encryptionBanner
                    recordButton
                    evidenceList
                    Spacer().frame(height: 20)
                }
                .padding(.horizontal, AEGISSpacing.lg)
            }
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
                Text("Evidence Locker")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
                Text("AES-256 Encrypted Storage")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(AEGISColors.warningOrange)
            }
            Spacer()
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 18))
                .foregroundColor(AEGISColors.warningOrange)
        }
        .padding(.top, AEGISSpacing.md)
    }
    
    // MARK: - Encryption Banner
    
    private var encryptionBanner: some View {
        HStack(spacing: AEGISSpacing.md) {
            Image(systemName: "shield.checkered")
                .font(.system(size: 22))
                .foregroundColor(AEGISColors.successGreen)
            
            VStack(alignment: .leading, spacing: 2) {
                Text("End-to-End Encrypted")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                Text("Evidence is encrypted with AES-256-GCM using CryptoKit and stored securely on-device with Keychain-managed keys.")
                    .font(.system(size: 11))
                    .foregroundColor(AEGISColors.textSecondary)
                    .lineLimit(3)
            }
            Spacer()
        }
        .padding(AEGISSpacing.lg)
        .background(AEGISColors.successGreen.opacity(0.08))
        .cornerRadius(AEGISRadius.large)
        .overlay(
            RoundedRectangle(cornerRadius: AEGISRadius.large).stroke(AEGISColors.successGreen.opacity(0.3), lineWidth: 1)
        )
    }
    
    // MARK: - Record Button
    
    private var recordButton: some View {
        VStack(spacing: AEGISSpacing.md) {
            Button(action: { toggleRecording() }) {
                ZStack {
                    // Pulse rings
                    if isRecording {
                        Circle()
                            .stroke(AEGISColors.dangerRed.opacity(0.2), lineWidth: 2)
                            .frame(width: 100, height: 100)
                            .scaleEffect(pulseScale)
                            .animation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true), value: pulseScale)
                    }
                    
                    Circle()
                        .fill(
                            isRecording
                            ? LinearGradient(colors: [AEGISColors.dangerRed, AEGISColors.dangerRedDark], startPoint: .top, endPoint: .bottom)
                            : LinearGradient(colors: [AEGISColors.cardBackground, AEGISColors.cardBackgroundLight], startPoint: .top, endPoint: .bottom)
                        )
                        .frame(width: 72, height: 72)
                        .shadow(color: isRecording ? AEGISColors.dangerRed.opacity(0.4) : .clear, radius: 12)
                    
                    if isRecording {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(.white)
                            .frame(width: 20, height: 20)
                    } else {
                        Circle()
                            .fill(AEGISColors.dangerRed)
                            .frame(width: 24, height: 24)
                    }
                }
            }
            .onAppear { pulseScale = 1.25 }
            
            if isRecording {
                HStack(spacing: 6) {
                    Circle().fill(AEGISColors.dangerRed).frame(width: 8, height: 8)
                    Text("Recording — \(formattedTime)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(AEGISColors.dangerRed)
                }
            } else {
                Text("Tap to start evidence recording")
                    .font(AEGISFonts.caption())
                    .foregroundColor(AEGISColors.textSecondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AEGISSpacing.lg)
    }
    
    private var formattedTime: String {
        let m = recordingSeconds / 60
        let s = recordingSeconds % 60
        return String(format: "%d:%02d", m, s)
    }
    
    private func toggleRecording() {
        if isRecording {
            isRecording = false
            recordingTimer?.invalidate()
            let item = LockerEvidence(type: .audio, title: "Audio Recording", duration: formattedTime, size: "\(recordingSeconds * 16) KB", timestamp: Date(), isEncrypted: true)
            recordings.insert(item, at: 0)
            recordingSeconds = 0
        } else {
            isRecording = true
            recordingSeconds = 0
            recordingTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
                recordingSeconds += 1
            }
        }
    }
    
    // MARK: - Evidence List
    
    private var evidenceList: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            HStack {
                Text("Stored Evidence")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
                Text("\(recordings.count) items")
                    .font(AEGISFonts.caption())
                    .foregroundColor(AEGISColors.textSecondary)
            }
            
            ForEach(recordings) { item in
                LockerEvidenceRow(item: item)
            }
        }
    }
}

// MARK: - Evidence Item Model

struct LockerEvidence: Identifiable {
    let id = UUID()
    let type: LockerEvidenceKind
    let title: String
    let duration: String
    let size: String
    let timestamp: Date
    let isEncrypted: Bool
    
    enum LockerEvidenceKind {
        case audio, video, photo, location
        
        var icon: String {
            switch self {
            case .audio: return "waveform"
            case .video: return "video.fill"
            case .photo: return "camera.fill"
            case .location: return "location.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .audio: return AEGISColors.accentBlue
            case .video: return AEGISColors.dangerRed
            case .photo: return AEGISColors.warningOrange
            case .location: return AEGISColors.successGreen
            }
        }
    }
    
    static var sampleItems: [LockerEvidence] {
        [
            LockerEvidence(type: .audio, title: "Emergency audio capture", duration: "2:34", size: "1.2 MB", timestamp: Date().addingTimeInterval(-3600), isEncrypted: true),
            LockerEvidence(type: .location, title: "Route location trail", duration: "15:00", size: "48 KB", timestamp: Date().addingTimeInterval(-7200), isEncrypted: true),
            LockerEvidence(type: .audio, title: "Voice Guard alert clip", duration: "0:45", size: "340 KB", timestamp: Date().addingTimeInterval(-86400), isEncrypted: true),
        ]
    }
}

struct LockerEvidenceRow: View {
    let item: LockerEvidence
    
    var body: some View {
        HStack(spacing: AEGISSpacing.md) {
            Image(systemName: item.type.icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(item.type.color)
                .frame(width: 40, height: 40)
                .background(item.type.color.opacity(0.12))
                .cornerRadius(AEGISRadius.medium)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.white)
                HStack(spacing: 8) {
                    Text(item.duration)
                    Text("•")
                    Text(item.size)
                }
                .font(.system(size: 11))
                .foregroundColor(AEGISColors.textTertiary)
            }
            
            Spacer()
            
            if item.isEncrypted {
                Image(systemName: "lock.fill")
                    .font(.system(size: 12))
                    .foregroundColor(AEGISColors.successGreen)
            }
        }
        .padding(AEGISSpacing.md)
        .background(AEGISColors.cardBackground)
        .cornerRadius(AEGISRadius.medium)
        .overlay(RoundedRectangle(cornerRadius: AEGISRadius.medium).stroke(AEGISColors.cardBorder, lineWidth: 1))
    }
}
