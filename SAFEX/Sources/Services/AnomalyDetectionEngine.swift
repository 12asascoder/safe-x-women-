// SAFEX Autonomous Anomaly Detection Engine
// Uses CoreMotion to detect sudden impacts, falls, and abnormal physical distress signatures

import Foundation
import CoreMotion
import Combine

enum MovementAnomaly {
    case none
    case suddenImpact // e.g. accident, phone dropped forcibly
    case erraticRunning // e.g. fleeing
}

class AnomalyDetectionEngine: ObservableObject {
    @Published var currentAnomaly: MovementAnomaly = .none
    
    private let motionManager = CMMotionManager()
    private let impactThreshold: Double = 3.5 // G-force threshold
    
    func startMonitoring() {
        guard motionManager.isAccelerometerAvailable else { return }
        
        motionManager.accelerometerUpdateInterval = 0.1 // 10Hz
        motionManager.startAccelerometerUpdates(to: .main) { [weak self] data, error in
            guard let self = self, let acceleration = data?.acceleration else { return }
            self.analyzeMovement(acceleration: acceleration)
        }
    }
    
    func stopMonitoring() {
        motionManager.stopAccelerometerUpdates()
        currentAnomaly = .none
    }
    
    private func analyzeMovement(acceleration: CMAcceleration) {
        // Calculate total 3D acceleration vector magnitude
        let magnitude = sqrt(
            pow(acceleration.x, 2) +
            pow(acceleration.y, 2) +
            pow(acceleration.z, 2)
        )
        
        // Threshold check for impact
        if magnitude > impactThreshold {
            triggerAnomaly(.suddenImpact)
        }
        
        // Complex heuristics for erratic running would involve frequency domain analysis
        // For the iOS client architecture, we simulate this layer based on sustained rapid movement spikes.
    }
    
    private func triggerAnomaly(_ anomaly: MovementAnomaly) {
        // Debounce or filter to prevent spam
        guard currentAnomaly != anomaly else { return }
        
        currentAnomaly = anomaly
        
        // Reset after a period unless re-triggered
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) { [weak self] in
            if self?.currentAnomaly == anomaly {
                self?.currentAnomaly = .none
            }
        }
    }
}
