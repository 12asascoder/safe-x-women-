// SAFEX Distress Detection Service
// AVFoundation-based audio monitoring for distress phrases and panic tones

import Foundation
import AVFoundation
import Combine

/// Monitors audio for distress signals using speech analysis
class DistressDetectionService: ObservableObject {
    @Published var isMonitoring: Bool = false
    @Published var isDistressDetected: Bool = false
    @Published var detectedPhrase: String?
    @Published var confidenceLevel: Double = 0.0
    @Published var audioLevel: Float = 0.0
    
    private var audioRecorder: AVAudioRecorder?
    private var monitoringTimer: Timer?
    
    // Distress phrases to detect
    private let distressPhrases = [
        "help", "help me", "stop", "let me go",
        "someone help", "call police", "fire",
        "leave me alone", "get away", "don't touch me",
        "emergency", "save me", "please help"
    ]
    
    init() {}
    
    // MARK: - Monitoring Control
    
    /// Starts audio monitoring for distress signals
    func startMonitoring() {
        guard !isMonitoring else { return }
        
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.record, mode: .measurement, options: [.duckOthers])
            try audioSession.setActive(true)
            
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatAppleLossless),
                AVSampleRateKey: 44100.0,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.max.rawValue
            ]
            
            let url = FileManager.default.temporaryDirectory.appendingPathComponent("distress_monitor.m4a")
            audioRecorder = try AVAudioRecorder(url: url, settings: settings)
            audioRecorder?.isMeteringEnabled = true
            audioRecorder?.record()
            
            isMonitoring = true
            startAudioLevelMonitoring()
            
        } catch {
            print("Failed to start distress monitoring: \(error.localizedDescription)")
        }
    }
    
    /// Stops audio monitoring
    func stopMonitoring() {
        audioRecorder?.stop()
        audioRecorder = nil
        monitoringTimer?.invalidate()
        monitoringTimer = nil
        isMonitoring = false
        isDistressDetected = false
    }
    
    /// Toggle monitoring on/off
    func toggleMonitoring() {
        if isMonitoring {
            stopMonitoring()
        } else {
            startMonitoring()
        }
    }
    
    // MARK: - Audio Analysis
    
    private func startAudioLevelMonitoring() {
        monitoringTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.analyzeAudioLevel()
        }
    }
    
    private func analyzeAudioLevel() {
        guard let recorder = audioRecorder else { return }
        recorder.updateMeters()
        
        let level = recorder.averagePower(forChannel: 0)
        let normalizedLevel = max(0, (level + 50) / 50) // Normalize from -50...0 to 0...1
        
        DispatchQueue.main.async {
            self.audioLevel = normalizedLevel
            
            // Simulate distress detection based on loud sounds
            // In production, this would use Speech framework or ML model
            if normalizedLevel > 0.8 {
                self.simulateDistressDetection()
            }
        }
    }
    
    /// Simulates distress detection (in production, would use Speech/ML)
    private func simulateDistressDetection() {
        guard !isDistressDetected else { return }
        
        DispatchQueue.main.async {
            self.isDistressDetected = true
            self.detectedPhrase = "Help detected"
            self.confidenceLevel = 0.87
        }
    }
    
    /// Manually trigger distress (for testing/demo)
    func triggerDistress() {
        DispatchQueue.main.async {
            self.isDistressDetected = true
            self.detectedPhrase = "Manual trigger"
            self.confidenceLevel = 1.0
        }
    }
    
    /// Reset distress state
    func resetDistress() {
        DispatchQueue.main.async {
            self.isDistressDetected = false
            self.detectedPhrase = nil
            self.confidenceLevel = 0.0
        }
    }
}
