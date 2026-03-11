// SAFEX Global Navigation & Routing Engine
// Provides multi-modal route calculation worldwide using Apple native Maps API

import Foundation
import MapKit
import Combine

class MapNavigationService: ObservableObject {
    @Published var activeRoute: MKRoute?
    @Published var isCalculatingRoute: Bool = false
    @Published var routeError: Error?
    
    /// Request a global route using Apple's MKDirections API
    func calculateGlobalRoute(from source: CLLocationCoordinate2D, to destination: CLLocationCoordinate2D, transportType: MKDirectionsTransportType) async throws -> MKRoute {
        
        let request = MKDirections.Request()
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: source))
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: destination))
        request.transportType = transportType
        request.requestsAlternateRoutes = true // Get multiple options to evaluate safety
        
        let directions = MKDirections(request: request)
        
        do {
            let response = try await directions.calculate()
            guard let safestRoute = response.routes.first else {
                throw NSError(domain: "AEGIS", code: 404, userInfo: [NSLocalizedDescriptionKey: "No viable routes found."])
            }
            return safestRoute
        } catch {
            throw error
        }
    }
}
