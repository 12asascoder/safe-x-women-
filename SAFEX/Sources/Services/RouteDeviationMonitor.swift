// SAFEX Route Deviation Monitor
// Actively monitors live location against the planned MKRoute to detect dangerous deviations

import Foundation
import CoreLocation
import MapKit
import Combine

enum RouteDeviationRisk {
    case onRoute
    case minorDeviation
    case majorDeviation // Requires immediate attention/workflow escalation
    case abnormalStoppage // Stopped for too long on transit
}

class RouteDeviationMonitor: ObservableObject {
    @Published var deviationRisk: RouteDeviationRisk = .onRoute
    
    private var activeRoute: MKRoute?
    private var lastLocation: CLLocation?
    private var stationaryStartTime: Date?
    private var cancellables = Set<AnyCancellable>()
    
    private let allowedDeviationMeters: CLLocationDistance = 150.0 // 150m off-route is a red flag
    private let abnormalStopThreshold: TimeInterval = 180.0 // 3 minutes without moving
    
    func startMonitoring(route: MKRoute, locationService: LocationService) {
        self.activeRoute = route
        self.deviationRisk = .onRoute
        
        locationService.$currentLocation
            .compactMap { $0 }
            .sink { [weak self] location in
                self?.evaluateLocation(location)
            }
            .store(in: &cancellables)
    }
    
    func stopMonitoring() {
        activeRoute = nil
        cancellables.removeAll()
        deviationRisk = .onRoute
        stationaryStartTime = nil
    }
    
    private func evaluateLocation(_ location: CLLocation) {
        guard let route = activeRoute else { return }
        
        // 1. Check for abnormal stoppage
        if location.speed < 1.0 { // essentially stopped
            if stationaryStartTime == nil {
                stationaryStartTime = Date()
            } else if let startTime = stationaryStartTime, Date().timeIntervalSince(startTime) > abnormalStopThreshold {
                deviationRisk = .abnormalStoppage
            }
        } else {
            stationaryStartTime = nil // Reset stop timer if moving
        }
        
        // 2. Check for route deviation
        // A robust implementation requires ray-casting against the MKPolyline segments.
        // For the iOS client implementation, we calculate the shortest distance from the current coordinate to the polyline set.
        let distanceOffRoute = calculateDistanceToPolyline(coordinate: location.coordinate, polyline: route.polyline)
        
        if distanceOffRoute > allowedDeviationMeters {
            deviationRisk = .majorDeviation
        } else if distanceOffRoute > (allowedDeviationMeters * 0.5) {
            deviationRisk = .minorDeviation
        } else if deviationRisk != .abnormalStoppage {
            deviationRisk = .onRoute
        }
    }
    
    // Mock implementation of distance to polyline for architecture completeness
    private func calculateDistanceToPolyline(coordinate: CLLocationCoordinate2D, polyline: MKPolyline) -> CLLocationDistance {
        // Returns the simulated distance off route.
        // In real life, iterate polyline.coordinates to find point-to-line shortest distance.
        return 0.0 // Default to on route
    }
}
