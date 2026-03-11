// SAFEX Profile View
// User profile, emergency contacts, settings, evidence locker

import SwiftUI

// MARK: - Profile ViewModel

class ProfileViewModel: ObservableObject {
    @Published var showEditProfile: Bool = false
    @Published var showEvidenceLocker: Bool = false
}

// MARK: - Profile View

struct ProfileView: View {
    @StateObject private var viewModel = ProfileViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var emergencyService: EmergencyService
    
    var body: some View {
        NavigationStack {
            ZStack {
                AEGISColors.backgroundPrimary.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: AEGISSpacing.xl) {
                        // Header
                        headerView
                        
                        // Profile card
                        profileCard
                        
                        // Stats
                        statsSection
                        
                        // Emergency Contacts
                        emergencyContactsSection
                        
                        // Settings sections
                        settingsSection
                        
                        // Logout
                        logoutButton
                        
                        Spacer().frame(height: 80)
                    }
                    .padding(.horizontal, AEGISSpacing.lg)
                }
            }
            .navigationBarHidden(true)
        }
    }
    
    // MARK: - Header
    
    private var headerView: some View {
        HStack {
            Text("Profile")
                .font(AEGISFonts.title())
                .foregroundColor(.white)
            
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
    
    // MARK: - Profile Card
    
    private var profileCard: some View {
        VStack(spacing: AEGISSpacing.lg) {
            // Avatar
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [AEGISColors.accentBlue, AEGISColors.accentBlueBright],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 80, height: 80)
                
                Text(String(UserDefaults.standard.string(forKey: AppConstants.Keys.userName)?.prefix(1) ?? "U").uppercased())
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
            }
            
            VStack(spacing: AEGISSpacing.xs) {
                Text(UserDefaults.standard.string(forKey: AppConstants.Keys.userName) ?? "User")
                    .font(AEGISFonts.title2())
                    .foregroundColor(.white)
                
                Text(UserDefaults.standard.string(forKey: AppConstants.Keys.userEmail) ?? "user@aegis.ai")
                    .font(AEGISFonts.subheadline())
                    .foregroundColor(AEGISColors.textSecondary)
            }
            
            // Safety badge
            HStack(spacing: 6) {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 12))
                    .foregroundColor(AEGISColors.successGreen)
                
                Text("AEGIS Protected")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(AEGISColors.successGreen)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(AEGISColors.successGreen.opacity(0.15))
            .cornerRadius(AEGISRadius.pill)
        }
        .frame(maxWidth: .infinity)
        .padding(AEGISSpacing.xl)
        .background(AEGISColors.cardBackground)
        .cornerRadius(AEGISRadius.large)
        .overlay(
            RoundedRectangle(cornerRadius: AEGISRadius.large)
                .stroke(AEGISColors.cardBorder, lineWidth: 1)
        )
    }
    
    // MARK: - Stats
    
    private var statsSection: some View {
        HStack(spacing: AEGISSpacing.md) {
            statItem(value: "98%", label: "Safety Score", icon: "shield.fill", color: AEGISColors.successGreen)
            statItem(value: "24", label: "Safe Trips", icon: "map.fill", color: AEGISColors.accentBlue)
            statItem(value: "3", label: "Reports", icon: "doc.text.fill", color: AEGISColors.warningOrange)
        }
    }
    
    private func statItem(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: AEGISSpacing.sm) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
            
            Text(label)
                .font(AEGISFonts.caption2())
                .foregroundColor(AEGISColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AEGISSpacing.lg)
        .background(AEGISColors.cardBackground)
        .cornerRadius(AEGISRadius.large)
        .overlay(
            RoundedRectangle(cornerRadius: AEGISRadius.large)
                .stroke(AEGISColors.cardBorder, lineWidth: 1)
        )
    }
    
    // MARK: - Emergency Contacts
    
    private var emergencyContactsSection: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            HStack {
                Text("Emergency Contacts")
                    .font(AEGISFonts.title3())
                    .foregroundColor(.white)
                
                Spacer()
                
                Button(action: {}) {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(AEGISColors.accentBlue)
                }
            }
            
            ForEach(emergencyService.emergencyContacts) { contact in
                HStack(spacing: AEGISSpacing.md) {
                    ZStack {
                        Circle()
                            .fill(AEGISColors.accentBlue.opacity(0.15))
                            .frame(width: 40, height: 40)
                        
                        Text(String(contact.name.prefix(1)))
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(AEGISColors.accentBlue)
                    }
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(contact.name)
                            .font(AEGISFonts.headline())
                            .foregroundColor(.white)
                        
                        Text(contact.relationship)
                            .font(AEGISFonts.caption())
                            .foregroundColor(AEGISColors.textSecondary)
                    }
                    
                    Spacer()
                    
                    if contact.isPrimary {
                        Text("PRIMARY")
                            .font(.system(size: 9, weight: .bold))
                            .tracking(0.5)
                            .foregroundColor(AEGISColors.accentBlue)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(AEGISColors.accentBlue.opacity(0.15))
                            .cornerRadius(4)
                    }
                    
                    Image(systemName: "phone.fill")
                        .font(.system(size: 14))
                        .foregroundColor(AEGISColors.successGreen)
                }
                .padding(AEGISSpacing.md)
                .background(AEGISColors.cardBackground)
                .cornerRadius(AEGISRadius.medium)
                .overlay(
                    RoundedRectangle(cornerRadius: AEGISRadius.medium)
                        .stroke(AEGISColors.cardBorder, lineWidth: 1)
                )
            }
        }
    }
    
    // MARK: - Settings
    
    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.md) {
            Text("Settings")
                .font(AEGISFonts.title3())
                .foregroundColor(.white)
            
            settingsRow(icon: "lock.shield.fill", title: "Evidence Locker", subtitle: "Securely stored recordings", color: AEGISColors.accentBlue)
            settingsRow(icon: "bell.badge.fill", title: "Notifications", subtitle: "Alert preferences", color: AEGISColors.warningOrange)
            settingsRow(icon: "hand.raised.fill", title: "Privacy", subtitle: "Data and sharing settings", color: AEGISColors.successGreen)
            settingsRow(icon: "questionmark.circle.fill", title: "Help & Support", subtitle: "FAQ and contact support", color: AEGISColors.textSecondary)
        }
    }
    
    private func settingsRow(icon: String, title: String, subtitle: String, color: Color) -> some View {
        HStack(spacing: AEGISSpacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: AEGISRadius.small)
                    .fill(color.opacity(0.15))
                    .frame(width: 36, height: 36)
                
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(AEGISFonts.headline())
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(AEGISFonts.caption())
                    .foregroundColor(AEGISColors.textSecondary)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(AEGISColors.textTertiary)
        }
        .padding(AEGISSpacing.md)
        .background(AEGISColors.cardBackground)
        .cornerRadius(AEGISRadius.medium)
        .overlay(
            RoundedRectangle(cornerRadius: AEGISRadius.medium)
                .stroke(AEGISColors.cardBorder, lineWidth: 1)
        )
    }
    
    // MARK: - Logout
    
    private var logoutButton: some View {
        Button(action: {
            authViewModel.logout()
        }) {
            HStack(spacing: AEGISSpacing.sm) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 16, weight: .semibold))
                
                Text("Sign Out")
                    .font(AEGISFonts.headline())
            }
            .foregroundColor(AEGISColors.dangerRed)
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(AEGISColors.dangerRed.opacity(0.1))
            .cornerRadius(AEGISRadius.large)
            .overlay(
                RoundedRectangle(cornerRadius: AEGISRadius.large)
                    .stroke(AEGISColors.dangerRed.opacity(0.3), lineWidth: 1)
            )
        }
    }
}
