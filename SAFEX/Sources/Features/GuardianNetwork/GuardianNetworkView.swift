// SAFEX Guardian Network View
// Trusted contacts management & emergency alert network (Thesis Section 4.3)

import SwiftUI

struct GuardianNetworkView: View {
    @EnvironmentObject var emergencyService: EmergencyService
    @Environment(\.dismiss) var dismiss
    
    @State private var showAddContact = false
    @State private var newName = ""
    @State private var newPhone = ""
    @State private var newRelation = ""
    @State private var cardAppeared = false
    
    var body: some View {
        ZStack {
            AEGISColors.backgroundPrimary.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: AEGISSpacing.xl) {
                    header
                    networkStatusCard
                    guardiansList
                    addContactButton
                    protocolsSection
                    Spacer().frame(height: 20)
                }
                .padding(.horizontal, AEGISSpacing.lg)
            }
        }
        .sheet(isPresented: $showAddContact) {
            addContactSheet
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) { cardAppeared = true }
        }
    }
    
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
                Text("Guardian Network")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundColor(.white)
                Text("Adaptive Emergency Response AI")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(AEGISColors.accentBlue)
            }
            Spacer()
            Image(systemName: "person.3.fill")
                .font(.system(size: 16))
                .foregroundColor(AEGISColors.accentBlue)
        }
        .padding(.top, AEGISSpacing.md)
    }
    
    // MARK: - Network Status
    
    private var networkStatusCard: some View {
        VStack(spacing: AEGISSpacing.md) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Network Status")
                        .font(.system(size: 13))
                        .foregroundColor(AEGISColors.textSecondary)
                    Text("Active & Ready")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(AEGISColors.successGreen)
                }
                Spacer()
                ZStack {
                    Circle()
                        .fill(AEGISColors.successGreen.opacity(0.12))
                        .frame(width: 52, height: 52)
                    Image(systemName: "shield.checkered")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(AEGISColors.successGreen)
                }
            }
            
            Divider().background(AEGISColors.cardBorder)
            
            HStack(spacing: 0) {
                networkStat(label: "Guardians", value: "\(emergencyService.emergencyContacts.count)", icon: "person.2.fill")
                Spacer()
                networkStat(label: "Response Time", value: "<30s", icon: "bolt.fill")
                Spacer()
                networkStat(label: "Coverage", value: "24/7", icon: "clock.fill")
            }
        }
        .padding(AEGISSpacing.lg)
        .background(AEGISColors.cardBackground)
        .cornerRadius(AEGISRadius.large)
        .overlay(RoundedRectangle(cornerRadius: AEGISRadius.large).stroke(AEGISColors.successGreen.opacity(0.2), lineWidth: 1))
        .opacity(cardAppeared ? 1 : 0)
        .offset(y: cardAppeared ? 0 : 20)
    }
    
    private func networkStat(label: String, value: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(AEGISColors.accentBlue)
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(AEGISColors.textTertiary)
        }
    }
    
    // MARK: - Guardians List
    
    private var guardiansList: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            Text("Emergency Contacts")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
            
            ForEach(Array(emergencyService.emergencyContacts.enumerated()), id: \.element.id) { index, contact in
                GuardianContactRow(contact: contact) {
                    withAnimation { emergencyService.removeEmergencyContact(at: index) }
                }
                .transition(.asymmetric(insertion: .slide, removal: .opacity))
            }
        }
    }
    
    // MARK: - Add Contact Button
    
    private var addContactButton: some View {
        Button(action: { showAddContact = true }) {
            HStack(spacing: AEGISSpacing.sm) {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 18))
                Text("Add Guardian")
                    .font(.system(size: 15, weight: .semibold))
            }
            .foregroundColor(AEGISColors.accentBlue)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(AEGISColors.accentBlue.opacity(0.08))
            .cornerRadius(AEGISRadius.large)
            .overlay(
                RoundedRectangle(cornerRadius: AEGISRadius.large)
                    .stroke(AEGISColors.accentBlue.opacity(0.3), lineWidth: 1.5)
                    .strokeBorder(style: StrokeStyle(lineWidth: 1.5, dash: [8, 4]))
            )
        }
    }
    
    // MARK: - Protocols
    
    private var protocolsSection: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            Text("Auto-Response Protocols")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
            
            ProtocolRow(icon: "location.fill", title: "Live Location Sharing", desc: "Auto-share GPS coordinates with all guardians", active: true)
            ProtocolRow(icon: "mic.fill", title: "Audio Evidence Capture", desc: "Start encrypted recording during emergency", active: true)
            ProtocolRow(icon: "bell.badge.fill", title: "Instant Alert Notifications", desc: "Push alerts to all guardians within seconds", active: true)
            ProtocolRow(icon: "phone.arrow.up.right", title: "Emergency Services Dispatch", desc: "Auto-dial 112 / local emergency number", active: true)
            ProtocolRow(icon: "map.fill", title: "Safe Location Navigation", desc: "Guide to nearest police station or hospital", active: true)
        }
    }
    
    // MARK: - Add Contact Sheet
    
    private var addContactSheet: some View {
        ZStack {
            AEGISColors.backgroundPrimary.ignoresSafeArea()
            
            VStack(spacing: AEGISSpacing.xl) {
                Text("Add Guardian")
                    .font(AEGISFonts.title3())
                    .foregroundColor(.white)
                    .padding(.top, AEGISSpacing.xl)
                
                VStack(spacing: AEGISSpacing.md) {
                    sheetTextField(label: "Name", text: $newName, placeholder: "Guardian name")
                    sheetTextField(label: "Phone", text: $newPhone, placeholder: "+91 XXXXX XXXXX")
                    sheetTextField(label: "Relationship", text: $newRelation, placeholder: "e.g. Mother, Friend")
                }
                .padding(.horizontal, AEGISSpacing.lg)
                
                Button(action: {
                    let contact = EmergencyContact(name: newName, phone: newPhone, relationship: newRelation)
                    emergencyService.addEmergencyContact(contact)
                    newName = ""; newPhone = ""; newRelation = ""
                    showAddContact = false
                }) {
                    Text("Add Guardian")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(
                            LinearGradient(colors: [AEGISColors.accentBlue, AEGISColors.accentBlueBright], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(AEGISRadius.large)
                }
                .disabled(newName.isEmpty || newPhone.isEmpty)
                .opacity(newName.isEmpty || newPhone.isEmpty ? 0.4 : 1)
                .padding(.horizontal, AEGISSpacing.lg)
                
                Spacer()
            }
        }
        .presentationDetents([.fraction(0.5)])
    }
    
    private func sheetTextField(label: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(AEGISFonts.caption())
                .foregroundColor(AEGISColors.textSecondary)
            TextField(placeholder, text: text)
                .foregroundColor(.white)
                .padding(AEGISSpacing.md)
                .background(AEGISColors.cardBackground)
                .cornerRadius(AEGISRadius.medium)
                .overlay(RoundedRectangle(cornerRadius: AEGISRadius.medium).stroke(AEGISColors.cardBorder, lineWidth: 1))
        }
    }
}

// MARK: - Guardian Contact Row

struct GuardianContactRow: View {
    let contact: EmergencyContact
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: AEGISSpacing.md) {
            // Avatar
            ZStack {
                Circle()
                    .fill(contact.isPrimary ? AEGISColors.accentBlue.opacity(0.15) : AEGISColors.cardBackgroundLight)
                    .frame(width: 44, height: 44)
                Text(String(contact.name.prefix(1)).uppercased())
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(contact.isPrimary ? AEGISColors.accentBlue : AEGISColors.textSecondary)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(contact.name)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                    if contact.isPrimary {
                        Text("PRIMARY")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundColor(AEGISColors.accentBlue)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(AEGISColors.accentBlue.opacity(0.15))
                            .cornerRadius(AEGISRadius.pill)
                    }
                }
                Text("\(contact.relationship) • \(contact.phone)")
                    .font(.system(size: 11))
                    .foregroundColor(AEGISColors.textTertiary)
            }
            
            Spacer()
            
            Button(action: onDelete) {
                Image(systemName: "xmark.circle")
                    .font(.system(size: 16))
                    .foregroundColor(AEGISColors.textTertiary)
            }
        }
        .padding(AEGISSpacing.md)
        .background(AEGISColors.cardBackground)
        .cornerRadius(AEGISRadius.medium)
        .overlay(RoundedRectangle(cornerRadius: AEGISRadius.medium).stroke(AEGISColors.cardBorder, lineWidth: 1))
    }
}

struct ProtocolRow: View {
    let icon: String
    let title: String
    let desc: String
    let active: Bool
    
    var body: some View {
        HStack(spacing: AEGISSpacing.md) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(AEGISColors.accentBlue)
                .frame(width: 36, height: 36)
                .background(AEGISColors.accentBlue.opacity(0.1))
                .cornerRadius(AEGISRadius.medium)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.system(size: 13, weight: .semibold)).foregroundColor(.white)
                Text(desc).font(.system(size: 11)).foregroundColor(AEGISColors.textTertiary)
            }
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 16))
                .foregroundColor(AEGISColors.successGreen)
        }
        .padding(AEGISSpacing.md)
        .background(AEGISColors.cardBackground)
        .cornerRadius(AEGISRadius.medium)
        .overlay(RoundedRectangle(cornerRadius: AEGISRadius.medium).stroke(AEGISColors.cardBorder, lineWidth: 1))
    }
}
