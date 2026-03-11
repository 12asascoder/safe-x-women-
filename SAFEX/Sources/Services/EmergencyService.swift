// SAFEX Emergency Service
// Coordinates panic mode: location sharing, contact notification, recording

import Foundation
import CoreLocation
import Combine

/// Manages the emergency response lifecycle
class EmergencyService: ObservableObject {
    @Published var isEmergencyActive: Bool = false
    @Published var isPanicMode: Bool = false
    @Published var countdownSeconds: Int = AppConstants.emergencyCountdownSeconds
    @Published var isRecording: Bool = false
    @Published var isLocationShared: Bool = false
    @Published var isContactsNotified: Bool = false
    @Published var isServicesDispatched: Bool = false
    @Published var emergencyETA: Int = 4 // minutes
    @Published var emergencyContacts: [EmergencyContact] = EmergencyContact.defaultContacts
    @Published var autonomousState: EscalationState = .safe
    
    // Autonomous Workflow
    let autonomousWorkflow = AutonomousEmergencyWorkflow()
    
    private var countdownTimer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        setupWorkflowBindings()
    }
    
    private func setupWorkflowBindings() {
        // Listen to the autonomous workflow escalation state
        autonomousWorkflow.$currentState
            .receive(on: RunLoop.main)
            .sink { [weak self] state in
                self?.handleAutonomousStateChange(state)
            }
            .store(in: &cancellables)
    }
    
    private func handleAutonomousStateChange(_ state: EscalationState) {
        self.autonomousState = state
        
        switch state {
        case .warning:
            // Could trigger a local notification here
            print("SAFEX: Warning phase. Are you safe?")
        case .autoShare:
            // Auto share location without full panic
            self.isLocationShared = true
            self.isContactsNotified = true
        case .critical:
            // Full scale autonomous panic trigger
            if !self.isEmergencyActive {
                self.activateEmergency(location: nil)
            }
        case .safe:
            // Reset anything if needed, though usually cancelEmergency handles it
            break
        }
    }
    
    // MARK: - Emergency Activation
    
    /// Activates the full emergency protocol
    func activateEmergency(location: CLLocationCoordinate2D?) {
        guard !isEmergencyActive else { return }
        
        isEmergencyActive = true
        isPanicMode = true
        countdownSeconds = AppConstants.emergencyCountdownSeconds
        
        // Start countdown
        startCountdown()
        
        // Execute emergency procedures
        executeEmergencyProcedures(location: location)
    }
    
    /// Cancels the emergency and notifies contacts
    func cancelEmergency() {
        isEmergencyActive = false
        isPanicMode = false
        isRecording = false
        isLocationShared = false
        isContactsNotified = false
        isServicesDispatched = false
        countdownTimer?.invalidate()
        countdownTimer = nil
        countdownSeconds = AppConstants.emergencyCountdownSeconds
        
        // Reset autonomous state
        autonomousWorkflow.userConfirmedSafe()
    }
    
    /// Triggers SOS without distress detection
    func triggerSOS(location: CLLocationCoordinate2D?) {
        activateEmergency(location: location)
    }
    
    // MARK: - Emergency Procedures
    
    private func executeEmergencyProcedures(location: CLLocationCoordinate2D?) {
        // Step 1: Start audio recording immediately
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.isRecording = true
        }
        
        // Step 2: Share location with emergency contacts
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.isLocationShared = true
        }
        
        // Step 3: Notify emergency contacts
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.isContactsNotified = true
        }
        
        // Step 4: Alert emergency services
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            self.isServicesDispatched = true
        }
    }
    
    // MARK: - Countdown
    
    private func startCountdown() {
        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            
            if self.countdownSeconds > 0 {
                self.countdownSeconds -= 1
            } else {
                timer.invalidate()
                // Auto-confirm after countdown expires
            }
        }
    }
    
    // MARK: - Contact Management
    
    func addEmergencyContact(_ contact: EmergencyContact) {
        emergencyContacts.append(contact)
    }
    
    func removeEmergencyContact(at index: Int) {
        guard index < emergencyContacts.count else { return }
        emergencyContacts.remove(at: index)
    }
}

// MARK: - Emergency Contact Model

struct EmergencyContact: Identifiable, Codable {
    let id: UUID
    var name: String
    var phone: String
    var relationship: String
    var isPrimary: Bool
    
    init(id: UUID = UUID(), name: String, phone: String, relationship: String, isPrimary: Bool = false) {
        self.id = id
        self.name = name
        self.phone = phone
        self.relationship = relationship
        self.isPrimary = isPrimary
    }
    
    static var defaultContacts: [EmergencyContact] {
        [
            EmergencyContact(name: "Mom", phone: "+91 98765 43210", relationship: "Mother", isPrimary: true),
            EmergencyContact(name: "Dad", phone: "+91 98765 43211", relationship: "Father"),
            EmergencyContact(name: "Priya", phone: "+91 98765 43212", relationship: "Sister"),
            EmergencyContact(name: "Ananya", phone: "+91 98765 43213", relationship: "Best Friend"),
            EmergencyContact(name: "Women Helpline", phone: "1091", relationship: "Emergency Service"),
            EmergencyContact(name: "Police", phone: "112", relationship: "Emergency Service"),
        ]
    }
}
