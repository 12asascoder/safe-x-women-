// SAFEX Authentication Service
// Mock authentication with protocol-based abstraction for future Firebase integration

import Foundation
import Combine

// MARK: - Auth Protocol

protocol AuthenticationServiceProtocol {
    func login(email: String, password: String) async throws -> UserProfile
    func register(name: String, email: String, phone: String, password: String) async throws -> UserProfile
    func logout()
    var currentUser: UserProfile? { get }
    var isAuthenticated: Bool { get }
}

// MARK: - Mock Implementation

class AuthenticationService: AuthenticationServiceProtocol, ObservableObject {
    @Published var currentUser: UserProfile?
    @Published var isAuthenticated: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    
    init() {
        // Check for saved session
        if UserDefaults.standard.bool(forKey: AppConstants.Keys.isLoggedIn) {
            let name = UserDefaults.standard.string(forKey: AppConstants.Keys.userName) ?? "User"
            let email = UserDefaults.standard.string(forKey: AppConstants.Keys.userEmail) ?? "user@aegis.ai"
            currentUser = UserProfile(name: name, email: email, phone: "+1 (555) 0100")
            isAuthenticated = true
        }
    }
    
    func login(email: String, password: String) async throws -> UserProfile {
        await MainActor.run { isLoading = true }
        
        // Simulate network delay
        try await Task.sleep(nanoseconds: 1_500_000_000)
        
        guard !email.isEmpty, !password.isEmpty else {
            await MainActor.run {
                isLoading = false
                errorMessage = "Please enter both email and password."
            }
            throw AuthError.invalidCredentials
        }
        
        // Mock successful login
        let profile = UserProfile(
            name: email.components(separatedBy: "@").first?.capitalized ?? "User",
            email: email,
            phone: "+1 (555) 0100"
        )
        
        await MainActor.run {
            self.currentUser = profile
            self.isAuthenticated = true
            self.isLoading = false
            self.errorMessage = nil
            
            // Save session
            UserDefaults.standard.set(true, forKey: AppConstants.Keys.isLoggedIn)
            UserDefaults.standard.set(profile.name, forKey: AppConstants.Keys.userName)
            UserDefaults.standard.set(profile.email, forKey: AppConstants.Keys.userEmail)
        }
        
        return profile
    }
    
    func register(name: String, email: String, phone: String, password: String) async throws -> UserProfile {
        await MainActor.run { isLoading = true }
        
        // Simulate network delay
        try await Task.sleep(nanoseconds: 2_000_000_000)
        
        guard !name.isEmpty, !email.isEmpty, !password.isEmpty else {
            await MainActor.run {
                isLoading = false
                errorMessage = "Please fill in all required fields."
            }
            throw AuthError.invalidInput
        }
        
        let profile = UserProfile(name: name, email: email, phone: phone)
        
        await MainActor.run {
            self.currentUser = profile
            self.isAuthenticated = true
            self.isLoading = false
            self.errorMessage = nil
            
            UserDefaults.standard.set(true, forKey: AppConstants.Keys.isLoggedIn)
            UserDefaults.standard.set(profile.name, forKey: AppConstants.Keys.userName)
            UserDefaults.standard.set(profile.email, forKey: AppConstants.Keys.userEmail)
        }
        
        return profile
    }
    
    func logout() {
        currentUser = nil
        isAuthenticated = false
        UserDefaults.standard.set(false, forKey: AppConstants.Keys.isLoggedIn)
        UserDefaults.standard.removeObject(forKey: AppConstants.Keys.userName)
        UserDefaults.standard.removeObject(forKey: AppConstants.Keys.userEmail)
    }
}

// MARK: - Models

struct UserProfile: Identifiable, Codable {
    let id: UUID
    var name: String
    var email: String
    var phone: String
    var avatarURL: String?
    var safetyScore: Double
    var tripsCompleted: Int
    var reportsSubmitted: Int
    var joinDate: Date
    
    init(
        id: UUID = UUID(),
        name: String,
        email: String,
        phone: String,
        avatarURL: String? = nil,
        safetyScore: Double = 98.0,
        tripsCompleted: Int = 24,
        reportsSubmitted: Int = 3,
        joinDate: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.phone = phone
        self.avatarURL = avatarURL
        self.safetyScore = safetyScore
        self.tripsCompleted = tripsCompleted
        self.reportsSubmitted = reportsSubmitted
        self.joinDate = joinDate
    }
}

enum AuthError: Error, LocalizedError {
    case invalidCredentials
    case invalidInput
    case networkError
    case serverError
    
    var errorDescription: String? {
        switch self {
        case .invalidCredentials: return "Invalid email or password."
        case .invalidInput: return "Please fill in all required fields."
        case .networkError: return "Network connection failed."
        case .serverError: return "Server error. Please try again."
        }
    }
}
