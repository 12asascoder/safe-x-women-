// SAFEX Autonomous Emergency Workflow
// A state machine governing the escalation from passive warning to active emergency broadcast based on sensor inputs

import Foundation
import Combine

enum EscalationState: String, CaseIterable {
    case safe = "Safe"
    case warning = "Action Required"      // User has 15s to confirm safety
    case autoShare = "Auto-Sharing Trip"  // Escalated: Sharing live trip to guardians
    case critical = "Emergency Broadcast" // Final: Siren + Police + Camera
}

class AutonomousEmergencyWorkflow: ObservableObject {
    @Published var currentState: EscalationState = .safe
    @Published var remainingWarningSeconds: Int = 15
    
    // Injected services
    private var locationTracker: RouteDeviationMonitor?
    private var motionDetector: AnomalyDetectionEngine?
    private var cancellables = Set<AnyCancellable>()
    
    private var warningTimer: Timer?
    
    func attachSensors(deviation: RouteDeviationMonitor, anomaly: AnomalyDetectionEngine) {
        self.locationTracker = deviation
        self.motionDetector = anomaly
        
        // Listen to active route deviations
        deviation.$deviationRisk
            .receive(on: RunLoop.main)
            .sink { [weak self] risk in
                if risk == .majorDeviation || risk == .abnormalStoppage {
                    self?.triggerWarningPhase()
                }
            }
            .store(in: &cancellables)
        
        // Listen to physical impacts
        anomaly.$currentAnomaly
            .receive(on: RunLoop.main)
            .sink { [weak self] event in
                if event == .suddenImpact || event == .erraticRunning {
                    self?.triggerWarningPhase() // Or straight to .critical if G-force is extreme
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Escalation Chain
    
    private func triggerWarningPhase() {
        guard currentState == .safe else { return } // Prevent re-triggering if already escalated
        
        currentState = .warning
        remainingWarningSeconds = 15
        
        // Simulate local notification firing to prompt user: "Are you okay?"
        
        warningTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else { return }
            self.remainingWarningSeconds -= 1
            
            if self.remainingWarningSeconds <= 0 {
                self.escalateToAutoShare()
            }
        }
    }
    
    private func escalateToAutoShare() {
        warningTimer?.invalidate()
        currentState = .autoShare
        
        // Simulate auto-sharing location to Guardian network via SMS
        
        // Next escalation phase giving them 10 more seconds to stop the critical alarm
        remainingWarningSeconds = 10
        warningTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else { return }
            self.remainingWarningSeconds -= 1
            
            if self.remainingWarningSeconds <= 0 {
                self.escalateToCritical()
            }
        }
    }
    
    private func escalateToCritical() {
        warningTimer?.invalidate()
        currentState = .critical
        
        // Simulate: Trigger loud siren, activate mic, start camera recording
    }
    
    // MARK: - User Intervention
    
    func userConfirmedSafe() {
        warningTimer?.invalidate()
        currentState = .safe
        remainingWarningSeconds = 15
        
        // Reset anomalies
        if let motion = motionDetector {
            motion.currentAnomaly = .none
        }
        if let tracker = locationTracker {
            tracker.deviationRisk = .onRoute
        }
        
        // If we were auto-sharing, send an "All clear" message to guardians
    }
}
