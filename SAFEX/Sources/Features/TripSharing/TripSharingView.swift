// SAFEX Trip Sharing View
// Live location sharing with trusted contacts

import SwiftUI
import MapKit

struct TripSharingView: View {
    @EnvironmentObject var locationService: LocationService
    @EnvironmentObject var emergencyService: EmergencyService
    @Environment(\.dismiss) var dismiss
    
    @State private var isSharingActive = false
    @State private var destination = ""
    @State private var selectedContacts: Set<UUID> = []
    @State private var elapsedSeconds: Int = 0
    @State private var sharingTimer: Timer?
    @State private var mapRegion = MKCoordinateRegion(
        center: AppConstants.defaultLocation,
        span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03)
    )
    
    var body: some View {
        ZStack {
            AEGISColors.backgroundPrimary.ignoresSafeArea()
            ScrollView(showsIndicators: false) {
                VStack(spacing: AEGISSpacing.xl) {
                    header
                    if isSharingActive { liveTrackingCard; sharedWithSection; stopButton }
                    else { destinationInput; contactSelector; startButton }
                    Spacer().frame(height: 20)
                }
                .padding(.horizontal, AEGISSpacing.lg)
            }
        }
    }
    
    private var header: some View {
        HStack {
            Button(action: { dismiss() }) {
                Image(systemName: "chevron.left").font(.system(size: 16, weight: .semibold)).foregroundColor(.white)
                    .frame(width: 36, height: 36).background(AEGISColors.cardBackground).cornerRadius(18)
            }
            Spacer()
            VStack(spacing: 2) {
                Text("Share Live Trip").font(.system(size: 17, weight: .bold)).foregroundColor(.white)
                Text(isSharingActive ? "LIVE TRACKING" : "Setup Sharing")
                    .font(.system(size: 10, weight: .bold)).tracking(1)
                    .foregroundColor(isSharingActive ? AEGISColors.successGreen : AEGISColors.accentBlue)
            }
            Spacer()
            if isSharingActive {
                HStack(spacing: 4) {
                    Circle().fill(AEGISColors.successGreen).frame(width: 8, height: 8)
                    Text("LIVE").font(.system(size: 10, weight: .bold)).foregroundColor(AEGISColors.successGreen)
                }.padding(.horizontal, 8).padding(.vertical, 4)
                .background(AEGISColors.successGreen.opacity(0.15)).cornerRadius(AEGISRadius.pill)
            } else {
                Image(systemName: "location.circle.fill").font(.system(size: 18)).foregroundColor(AEGISColors.accentBlue)
            }
        }.padding(.top, AEGISSpacing.md)
    }
    
    private var liveTrackingCard: some View {
        VStack(spacing: 0) {
            Map(initialPosition: .region(mapRegion)).frame(height: 180).cornerRadius(AEGISRadius.large)
                .allowsHitTesting(false).colorScheme(.dark)
            HStack(spacing: 0) {
                tripStat(label: "Elapsed", value: "\(elapsedSeconds/60):\(String(format: "%02d", elapsedSeconds%60))", icon: "clock.fill")
                Spacer()
                tripStat(label: "Destination", value: destination.isEmpty ? "N/A" : destination, icon: "mappin.circle.fill")
                Spacer()
                tripStat(label: "Shared", value: "\(selectedContacts.count)", icon: "person.2.fill")
            }.padding(AEGISSpacing.lg).background(AEGISColors.cardBackground).cornerRadius(AEGISRadius.large)
        }
    }
    
    private func tripStat(label: String, value: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 14)).foregroundColor(AEGISColors.accentBlue)
            Text(value).font(.system(size: 13, weight: .bold)).foregroundColor(.white).lineLimit(1)
            Text(label).font(.system(size: 10)).foregroundColor(AEGISColors.textTertiary)
        }
    }
    
    private var sharedWithSection: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            Text("Sharing With").font(.system(size: 15, weight: .bold)).foregroundColor(.white)
            ForEach(emergencyService.emergencyContacts.filter { selectedContacts.contains($0.id) }) { c in
                HStack(spacing: AEGISSpacing.md) {
                    ZStack {
                        Circle().fill(AEGISColors.successGreen.opacity(0.15)).frame(width: 36, height: 36)
                        Text(String(c.name.prefix(1))).font(.system(size: 14, weight: .bold)).foregroundColor(AEGISColors.successGreen)
                    }
                    VStack(alignment: .leading) {
                        Text(c.name).font(.system(size: 13, weight: .semibold)).foregroundColor(.white)
                        Text("Tracking your location").font(.system(size: 11)).foregroundColor(AEGISColors.successGreen)
                    }
                    Spacer()
                    Image(systemName: "checkmark.circle.fill").foregroundColor(AEGISColors.successGreen)
                }.padding(AEGISSpacing.md).background(AEGISColors.cardBackground).cornerRadius(AEGISRadius.medium)
            }
        }
    }
    
    private var destinationInput: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.sm) {
            Text("Where are you going?").font(.system(size: 15, weight: .bold)).foregroundColor(.white)
            HStack {
                Image(systemName: "mappin.circle.fill").foregroundColor(AEGISColors.dangerRed)
                TextField("Enter destination", text: $destination).foregroundColor(.white)
            }.padding(AEGISSpacing.lg).background(AEGISColors.cardBackground).cornerRadius(AEGISRadius.large)
            .overlay(RoundedRectangle(cornerRadius: AEGISRadius.large).stroke(AEGISColors.cardBorder, lineWidth: 1))
        }
    }
    
    private var contactSelector: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            Text("Share with guardians").font(.system(size: 15, weight: .bold)).foregroundColor(.white)
            ForEach(emergencyService.emergencyContacts) { contact in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        if selectedContacts.contains(contact.id) { selectedContacts.remove(contact.id) }
                        else { selectedContacts.insert(contact.id) }
                    }
                }) {
                    let sel = selectedContacts.contains(contact.id)
                    HStack(spacing: AEGISSpacing.md) {
                        ZStack {
                            Circle().fill(sel ? AEGISColors.accentBlue.opacity(0.15) : AEGISColors.cardBackgroundLight).frame(width: 40, height: 40)
                            Text(String(contact.name.prefix(1))).font(.system(size: 16, weight: .bold))
                                .foregroundColor(sel ? AEGISColors.accentBlue : AEGISColors.textSecondary)
                        }
                        VStack(alignment: .leading) {
                            Text(contact.name).font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                            Text(contact.relationship).font(.system(size: 11)).foregroundColor(AEGISColors.textTertiary)
                        }
                        Spacer()
                        Image(systemName: sel ? "checkmark.circle.fill" : "circle").font(.system(size: 20))
                            .foregroundColor(sel ? AEGISColors.accentBlue : AEGISColors.textTertiary)
                    }.padding(AEGISSpacing.md).background(AEGISColors.cardBackground).cornerRadius(AEGISRadius.medium)
                    .overlay(RoundedRectangle(cornerRadius: AEGISRadius.medium).stroke(sel ? AEGISColors.accentBlue.opacity(0.4) : AEGISColors.cardBorder, lineWidth: 1))
                }
            }
        }
    }
    
    private var startButton: some View {
        Button(action: { withAnimation { isSharingActive = true; sharingTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in elapsedSeconds += 1 } } }) {
            HStack { Image(systemName: "location.fill"); Text("Start Sharing").font(.system(size: 16, weight: .bold)) }
                .foregroundColor(.white).frame(maxWidth: .infinity).frame(height: 52)
                .background(LinearGradient(colors: [AEGISColors.accentBlue, AEGISColors.accentBlueBright], startPoint: .leading, endPoint: .trailing))
                .cornerRadius(AEGISRadius.large)
        }.disabled(selectedContacts.isEmpty).opacity(selectedContacts.isEmpty ? 0.4 : 1)
    }
    
    private var stopButton: some View {
        Button(action: { withAnimation { isSharingActive = false; sharingTimer?.invalidate() } }) {
            HStack { Image(systemName: "xmark.circle.fill"); Text("Stop Sharing").font(.system(size: 16, weight: .bold)) }
                .foregroundColor(.white).frame(maxWidth: .infinity).frame(height: 52)
                .background(LinearGradient(colors: [AEGISColors.dangerRed, AEGISColors.dangerRedDark], startPoint: .leading, endPoint: .trailing))
                .cornerRadius(AEGISRadius.large)
        }
    }
}
