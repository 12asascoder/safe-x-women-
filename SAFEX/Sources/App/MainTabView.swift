// SAFEX Main Tab View
// Custom tab bar navigation matching the design

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .home
    @EnvironmentObject var emergencyService: EmergencyService
    @EnvironmentObject var locationService: LocationService
    
    enum Tab: String, CaseIterable {
        case home = "Home"
        case navigate = "Navigate"
        case community = "Community"
        case profile = "Profile"
        
        var icon: String {
            switch self {
            case .home: return "house.fill"
            case .navigate: return "safari.fill"
            case .community: return "person.3.fill"
            case .profile: return "person.circle.fill"
            }
        }
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Content
            Group {
                switch selectedTab {
                case .home:
                    HomeDashboardView()
                case .navigate:
                    SafeNavigationView()
                case .community:
                    ReportingView()
                case .profile:
                    ProfileView()
                }
            }
            
            // Custom Tab Bar
            customTabBar
        }
        .ignoresSafeArea(.keyboard)
    }
    
    // MARK: - Custom Tab Bar
    
    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(Tab.allCases, id: \.self) { tab in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                }) {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 20, weight: selectedTab == tab ? .semibold : .regular))
                            .foregroundColor(selectedTab == tab ? AEGISColors.tabBarActive : AEGISColors.tabBarInactive)
                        
                        Text(tab.rawValue.uppercased())
                            .font(AEGISFonts.tabBarLabel())
                            .tracking(0.3)
                            .foregroundColor(selectedTab == tab ? AEGISColors.tabBarActive : AEGISColors.tabBarInactive)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 10)
                    .padding(.bottom, 6)
                }
            }
        }
        .padding(.bottom, 20) // Safe area padding
        .background(
            Rectangle()
                .fill(AEGISColors.tabBarBackground)
                .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: -5)
                .ignoresSafeArea(edges: .bottom)
        )
        .overlay(
            Rectangle()
                .fill(AEGISColors.cardBorder)
                .frame(height: 0.5),
            alignment: .top
        )
    }
}
