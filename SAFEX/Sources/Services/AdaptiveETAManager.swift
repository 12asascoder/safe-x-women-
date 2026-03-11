// SAFEX Adaptive ETA Manager
// Dynamically recalculates Estimated Time of Arrival based on live speed and route segments

import Foundation
import CoreLocation
import Combine
import MapKit

class AdaptiveETAManager: ObservableObject {
    @Published var currentETA: TimeInterval = 0
    @Published var remainingDistance: CLLocationDistance = 0
    
    private var activeRoute: MKRoute?
    private var lastLocation: CLLocation?
    private var cancellables = Set<AnyCancellable>()
    
    /// Starts adaptive tracking for an active route
    func startTracking(route: MKRoute, locationService: LocationService) {
        self.activeRoute = route
        self.currentETA = route.expectedTravelTime
        self.remainingDistance = route.distance
        
        locationService.$currentLocation
            .compactMap { $0 }
            .sink { [weak self] location in
                self?.updateETA(with: location)
            }
            .store(in: &cancellables)
    }
    
    func stopTracking() {
        activeRoute = nil
        cancellables.removeAll()
        currentETA = 0
        remainingDistance = 0
    }
    
    private func updateETA(with newLocation: CLLocation) {
        guard let route = activeRoute else { return }
        
        // Calculate speed (m/s)
        let speed = newLocation.speed > 0 ? newLocation.speed : 5.0 // Fallback nominal speed
        
        // Find nearest point on route to calculate remaining distance
        // (Simplified for iOS client mock: using straight line to destination)
        let destinationLoc = CLLocation(
            latitude: route.polyline.coordinate.latitude,
            longitude: route.polyline.coordinate.longitude
            // For a perfect implementation, we would evaluate distance along the MKPolyline segments.
            // But this gives a responsive adaptive approximation.
        )
        
        let distanceToDest = newLocation.distance(from: destinationLoc)
        remainingDistance = distanceToDest
        
        // Adaptive formula: Distance / Speed
        let rawETA = distanceToDest / speed
        
        // Smoothen ETA updates (alpha filter) to avoid nervous UI jumps
        currentETA = (currentETA * 0.7) + (rawETA * 0.3)
    }
}
