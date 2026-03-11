// SAFEX External App Integration Service
// Handles deep linking to ride-hailing services (Uber/Lyft) and emergency dialers

import Foundation
import UIKit
import CoreLocation

class ExternalAppIntegrationService {
    
    // MARK: - Ride Hailing Integration
    
    /// Opens the Uber app pre-filled with destination if installed, or web fallback
    static func orderUber(to destination: CLLocationCoordinate2D? = nil, from origin: CLLocationCoordinate2D? = nil) {
        var urlString = "uber://?action=setPickup&pickup=my_location"
        
        if let dest = destination {
            urlString += "&dropoff[latitude]=\(dest.latitude)&dropoff[longitude]=\(dest.longitude)"
        }
        
        openApp(url: urlString, fallback: "https://m.uber.com/ul/?action=setPickup&pickup=my_location")
    }
    
    /// Opens the Lyft app pre-filled with destination if installed, or web fallback
    static func orderLyft(to destination: CLLocationCoordinate2D? = nil) {
        var urlString = "lyft://ridetype?id=lyft"
        
        if let dest = destination {
            urlString += "&destination[latitude]=\(dest.latitude)&destination[longitude]=\(dest.longitude)"
        }
        
        openApp(url: urlString, fallback: "https://ride.lyft.com/")
    }
    
    // MARK: - Emergency Dialers
    
    /// Dials the local emergency number (e.g. 112, 911)
    static func dialEmergency() {
        // In a real global app, we would query the backend or local database
        // for the specific country's emergency number based on current CLPlacemark
        let currentLocalEmergencyNumber = "112"
        openApp(url: "tel://\(currentLocalEmergencyNumber)", fallback: nil)
    }
    
    /// Dials a specific trusted contact
    static func dialContact(phone: String) {
        let formattedStr = phone.components(separatedBy: CharacterSet.decimalDigits.inverted).joined()
        openApp(url: "tel://\(formattedStr)", fallback: nil)
    }
    
    // MARK: - Helper
    
    private static func openApp(url: String, fallback: String?) {
        guard let customURL = URL(string: url) else { return }
        
        if UIApplication.shared.canOpenURL(customURL) {
            UIApplication.shared.open(customURL, options: [:], completionHandler: nil)
        } else if let fallbackString = fallback, let webURL = URL(string: fallbackString) {
            UIApplication.shared.open(webURL, options: [:], completionHandler: nil)
        }
    }
}
