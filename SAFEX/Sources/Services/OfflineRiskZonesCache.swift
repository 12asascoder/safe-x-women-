// SAFEX Offline Risk Zones Cache
// Caches local high-risk geospatial data for offline fallback

import Foundation
import CoreLocation

struct OfflineRiskZone: Codable {
    let id: UUID
    let coordinateLat: Double
    let coordinateLon: Double
    let radiusMeters: Double
    let riskLevel: Int // 1-5 where 5 is critical
    let description: String
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: coordinateLat, longitude: coordinateLon)
    }
}

class OfflineRiskZonesCache {
    static let shared = OfflineRiskZonesCache()
    private let cacheKey = "AEGIS_Offline_Risk_Zones"
    
    private init() {}
    
    // In a production app, this would use SwiftData or CoreData.
    // For the architectural prototype, we use UserDefaults for fast local caching.
    
    func saveZones(_ zones: [OfflineRiskZone]) {
        do {
            let data = try JSONEncoder().encode(zones)
            UserDefaults.standard.set(data, forKey: cacheKey)
            print("SAFEX: Successfully cached \(zones.count) high-risk zones for offline use.")
        } catch {
            print("SAFEX: Failed to cache risk zones: \(error)")
        }
    }
    
    func loadCachedZones() -> [OfflineRiskZone] {
        guard let data = UserDefaults.standard.data(forKey: cacheKey) else {
            return []
        }
        
        do {
            let zones = try JSONDecoder().decode([OfflineRiskZone].self, from: data)
            return zones
        } catch {
            print("SAFEX: Failed to decode cached risk zones: \(error)")
            return []
        }
    }
    
    func isLocationInHighRiskZone(_ location: CLLocation) -> Bool {
        let cachedZones = loadCachedZones()
        
        for zone in cachedZones {
            let zoneLocation = CLLocation(latitude: zone.coordinateLat, longitude: zone.coordinateLon)
            let distance = location.distance(from: zoneLocation)
            
            if distance <= zone.radiusMeters && zone.riskLevel >= 4 {
                return true
            }
        }
        return false
    }
    
    // Simulate fetching and caching zones on app start
    func prefetchLocalData(for city: String) {
        // Mock data
        let sampleZones = [
            OfflineRiskZone(id: UUID(), coordinateLat: 12.9716, coordinateLon: 77.5946, radiusMeters: 500, riskLevel: 5, description: "Known unlit pathway"),
            OfflineRiskZone(id: UUID(), coordinateLat: 12.9352, coordinateLon: 77.6245, radiusMeters: 300, riskLevel: 4, description: "Prior reported incidents")
        ]
        saveZones(sampleZones)
    }
}
