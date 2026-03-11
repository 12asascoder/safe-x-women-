// SAFEX Location Service
// CoreLocation wrapper with Combine-based location updates

import Foundation
import CoreLocation
import Combine

/// Manages location tracking and publishes updates
class LocationService: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var currentLocation: CLLocation?
    @Published var currentCity: String = "Chennai, Tamil Nadu"
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var isTracking: Bool = false
    
    private let locationManager = CLLocationManager()
    private let geocoder = CLGeocoder()
    
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 10 // Update every 10 meters
        locationManager.allowsBackgroundLocationUpdates = false
        
        // Set default location for simulator/preview
        currentLocation = CLLocation(
            latitude: AppConstants.defaultLatitude,
            longitude: AppConstants.defaultLongitude
        )
    }
    
    // MARK: - Public Methods
    
    func requestPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    func requestAlwaysPermission() {
        locationManager.requestAlwaysAuthorization()
    }
    
    func startTracking() {
        startAdaptiveTracking()
    }
    
    func startAdaptiveTracking() {
        // allowsBackgroundLocationUpdates may ONLY be set to true when
        // the user has granted 'Always' authorization — otherwise CoreLocation
        // throws a fatal NSInternalInconsistencyException.
        if locationManager.authorizationStatus == .authorizedAlways {
            locationManager.allowsBackgroundLocationUpdates = true
        } else {
            locationManager.allowsBackgroundLocationUpdates = false
        }
        locationManager.pausesLocationUpdatesAutomatically = true
        locationManager.distanceFilter = 50 // 50 meters
        locationManager.stopUpdatingLocation()
        locationManager.startMonitoringSignificantLocationChanges()
        isTracking = true
        print("SAFEX: Adaptive Background Tracking Active (Battery Optimized)")
    }
    
    func startHighPrecisionTracking() {
        // Same guard: background updates require 'Always' authorization
        if locationManager.authorizationStatus == .authorizedAlways {
            locationManager.allowsBackgroundLocationUpdates = true
        } else {
            locationManager.allowsBackgroundLocationUpdates = false
        }
        locationManager.pausesLocationUpdatesAutomatically = false
        locationManager.distanceFilter = 5 // 5 meters
        locationManager.startUpdatingLocation()
        locationManager.stopMonitoringSignificantLocationChanges()
        isTracking = true
        print("SAFEX: High Precision Tracking Active (Critical State)")
    }
    
    func stopTracking() {
        locationManager.stopUpdatingLocation()
        locationManager.stopMonitoringSignificantLocationChanges()
        locationManager.allowsBackgroundLocationUpdates = false
        isTracking = false
        print("SAFEX: All Tracking Stopped")
    }
    
    /// Returns current coordinate or default
    var coordinate: CLLocationCoordinate2D {
        currentLocation?.coordinate ?? AppConstants.defaultLocation
    }
    
    // MARK: - CLLocationManagerDelegate
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        currentLocation = location
        reverseGeocode(location)
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            if !isTracking {
                startTracking()
            }
        case .denied, .restricted:
            stopTracking()
        default:
            break
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }
    
    // MARK: - Geocoding
    
    private func reverseGeocode(_ location: CLLocation) {
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            guard let placemark = placemarks?.first else { return }
            let city = placemark.locality ?? "Unknown"
            let state = placemark.administrativeArea ?? ""
            DispatchQueue.main.async {
                self?.currentCity = "\(city), \(state)"
            }
        }
    }
}
