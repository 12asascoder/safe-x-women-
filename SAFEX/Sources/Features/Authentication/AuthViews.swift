// SAFEX Authentication Views
// Login and Registration screens

import SwiftUI

// MARK: - Auth ViewModel

class AuthViewModel: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showSplash: Bool = true
    
    // Login fields
    @Published var loginEmail: String = ""
    @Published var loginPassword: String = ""
    
    // Register fields
    @Published var registerName: String = ""
    @Published var registerEmail: String = ""
    @Published var registerPhone: String = ""
    @Published var registerPassword: String = ""
    
    private let authService = AuthenticationService()
    
    init() {
        // Check saved session
        if UserDefaults.standard.bool(forKey: AppConstants.Keys.isLoggedIn) {
            isAuthenticated = true
        }
    }
    
    func login() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let _ = try await authService.login(email: loginEmail, password: loginPassword)
                await MainActor.run {
                    self.isAuthenticated = true
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    func register() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                let _ = try await authService.register(
                    name: registerName,
                    email: registerEmail,
                    phone: registerPhone,
                    password: registerPassword
                )
                await MainActor.run {
                    self.isAuthenticated = true
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    func logout() {
        authService.logout()
        isAuthenticated = false
        loginEmail = ""
        loginPassword = ""
    }
    
    func completeSplash() {
        showSplash = false
    }
}

// MARK: - Login View

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showRegister = false
    
    var body: some View {
        ZStack {
            AEGISColors.backgroundPrimary.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: AEGISSpacing.xxl) {
                    Spacer().frame(height: 60)
                    
                    // Logo
                    VStack(spacing: AEGISSpacing.md) {
                        Image(systemName: "shield.checkered")
                            .font(.system(size: 52, weight: .medium))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [AEGISColors.accentBlue, AEGISColors.accentBlueBright],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Text("SAFEX")
                            .font(.system(size: 28, weight: .bold))
                            .tracking(3)
                            .foregroundColor(.white)
                        
                        Text("Your AI Safety Companion")
                            .font(AEGISFonts.subheadline())
                            .foregroundColor(AEGISColors.textSecondary)
                    }
                    
                    // Login form
                    VStack(spacing: AEGISSpacing.lg) {
                        // Email field
                        VStack(alignment: .leading, spacing: AEGISSpacing.sm) {
                            Text("Email")
                                .font(AEGISFonts.caption())
                                .foregroundColor(AEGISColors.textSecondary)
                            
                            HStack {
                                Image(systemName: "envelope.fill")
                                    .foregroundColor(AEGISColors.textTertiary)
                                    .frame(width: 20)
                                
                                TextField("Enter your email", text: $authViewModel.loginEmail)
                                    .foregroundColor(.white)
                                    .autocapitalization(.none)
                                    .keyboardType(.emailAddress)
                                    .textContentType(.emailAddress)
                            }
                            .padding(AEGISSpacing.lg)
                            .background(AEGISColors.cardBackground)
                            .cornerRadius(AEGISRadius.medium)
                            .overlay(
                                RoundedRectangle(cornerRadius: AEGISRadius.medium)
                                    .stroke(AEGISColors.cardBorder, lineWidth: 1)
                            )
                        }
                        
                        // Password field
                        VStack(alignment: .leading, spacing: AEGISSpacing.sm) {
                            Text("Password")
                                .font(AEGISFonts.caption())
                                .foregroundColor(AEGISColors.textSecondary)
                            
                            HStack {
                                Image(systemName: "lock.fill")
                                    .foregroundColor(AEGISColors.textTertiary)
                                    .frame(width: 20)
                                
                                SecureField("Enter your password", text: $authViewModel.loginPassword)
                                    .foregroundColor(.white)
                                    .textContentType(.password)
                            }
                            .padding(AEGISSpacing.lg)
                            .background(AEGISColors.cardBackground)
                            .cornerRadius(AEGISRadius.medium)
                            .overlay(
                                RoundedRectangle(cornerRadius: AEGISRadius.medium)
                                    .stroke(AEGISColors.cardBorder, lineWidth: 1)
                            )
                        }
                        
                        // Error message
                        if let error = authViewModel.errorMessage {
                            Text(error)
                                .font(AEGISFonts.caption())
                                .foregroundColor(AEGISColors.dangerRed)
                                .multilineTextAlignment(.center)
                        }
                        
                        // Login button
                        PrimaryActionButton(
                            title: "Sign In",
                            icon: "arrow.right",
                            isLoading: authViewModel.isLoading
                        ) {
                            authViewModel.login()
                        }
                        .padding(.top, AEGISSpacing.sm)
                        
                        // Divider
                        HStack {
                            Rectangle()
                                .fill(AEGISColors.cardBorder)
                                .frame(height: 1)
                            Text("OR")
                                .font(AEGISFonts.caption())
                                .foregroundColor(AEGISColors.textTertiary)
                            Rectangle()
                                .fill(AEGISColors.cardBorder)
                                .frame(height: 1)
                        }
                        
                        // Register link
                        Button(action: { showRegister = true }) {
                            Text("Create a new account")
                                .font(AEGISFonts.subheadline())
                                .foregroundColor(AEGISColors.accentBlue)
                        }
                        
                        // Skip for demo
                        Button(action: {
                            authViewModel.loginEmail = "demo@aegis.ai"
                            authViewModel.loginPassword = "demo123"
                            authViewModel.login()
                        }) {
                            Text("Skip - Demo Mode")
                                .font(AEGISFonts.caption())
                                .foregroundColor(AEGISColors.textTertiary)
                                .underline()
                        }
                        .padding(.top, AEGISSpacing.sm)
                    }
                    .padding(.horizontal, AEGISSpacing.lg)
                }
            }
        }
        .sheet(isPresented: $showRegister) {
            RegisterView()
                .environmentObject(authViewModel)
        }
    }
}

// MARK: - Register View

struct RegisterView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            AEGISColors.backgroundPrimary.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: AEGISSpacing.xxl) {
                    // Header
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(AEGISColors.textSecondary)
                                .frame(width: 36, height: 36)
                                .background(AEGISColors.cardBackground)
                                .cornerRadius(18)
                        }
                        Spacer()
                    }
                    .padding(.top, AEGISSpacing.lg)
                    
                    VStack(spacing: AEGISSpacing.sm) {
                        Text("Create Account")
                            .font(AEGISFonts.title())
                            .foregroundColor(.white)
                        
                        Text("Join the SAFEX safety network")
                            .font(AEGISFonts.subheadline())
                            .foregroundColor(AEGISColors.textSecondary)
                    }
                    
                    VStack(spacing: AEGISSpacing.lg) {
                        AuthTextField(label: "Full Name", icon: "person.fill", text: $authViewModel.registerName, placeholder: "Enter your name")
                        
                        AuthTextField(label: "Email", icon: "envelope.fill", text: $authViewModel.registerEmail, placeholder: "Enter your email", keyboardType: .emailAddress)
                        
                        AuthTextField(label: "Phone", icon: "phone.fill", text: $authViewModel.registerPhone, placeholder: "+1 (555) 000-0000", keyboardType: .phonePad)
                        
                        VStack(alignment: .leading, spacing: AEGISSpacing.sm) {
                            Text("Password")
                                .font(AEGISFonts.caption())
                                .foregroundColor(AEGISColors.textSecondary)
                            
                            HStack {
                                Image(systemName: "lock.fill")
                                    .foregroundColor(AEGISColors.textTertiary)
                                    .frame(width: 20)
                                
                                SecureField("Create a password", text: $authViewModel.registerPassword)
                                    .foregroundColor(.white)
                            }
                            .padding(AEGISSpacing.lg)
                            .background(AEGISColors.cardBackground)
                            .cornerRadius(AEGISRadius.medium)
                            .overlay(
                                RoundedRectangle(cornerRadius: AEGISRadius.medium)
                                    .stroke(AEGISColors.cardBorder, lineWidth: 1)
                            )
                        }
                        
                        if let error = authViewModel.errorMessage {
                            Text(error)
                                .font(AEGISFonts.caption())
                                .foregroundColor(AEGISColors.dangerRed)
                        }
                        
                        PrimaryActionButton(
                            title: "Create Account",
                            icon: "person.badge.plus",
                            isLoading: authViewModel.isLoading
                        ) {
                            authViewModel.register()
                        }
                        .padding(.top, AEGISSpacing.sm)
                    }
                }
                .padding(.horizontal, AEGISSpacing.lg)
            }
        }
    }
}

// MARK: - Auth Text Field

struct AuthTextField: View {
    let label: String
    let icon: String
    @Binding var text: String
    var placeholder: String = ""
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        VStack(alignment: .leading, spacing: AEGISSpacing.sm) {
            Text(label)
                .font(AEGISFonts.caption())
                .foregroundColor(AEGISColors.textSecondary)
            
            HStack {
                Image(systemName: icon)
                    .foregroundColor(AEGISColors.textTertiary)
                    .frame(width: 20)
                
                TextField(placeholder, text: $text)
                    .foregroundColor(.white)
                    .keyboardType(keyboardType)
                    .autocapitalization(.none)
            }
            .padding(AEGISSpacing.lg)
            .background(AEGISColors.cardBackground)
            .cornerRadius(AEGISRadius.medium)
            .overlay(
                RoundedRectangle(cornerRadius: AEGISRadius.medium)
                    .stroke(AEGISColors.cardBorder, lineWidth: 1)
            )
        }
    }
}
