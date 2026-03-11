// SAFEX Safe Navigation View
// Full tactical navigation with geocoding, transport mode picker, live MapKit routing

import SwiftUI
import MapKit
import Combine

// MARK: - Transport Mode

enum TransportMode: String, CaseIterable, Identifiable {
    case walking = "Walking"
    case auto = "Auto Rickshaw"
    case car = "Car"
    case publicTransport = "Public Transport"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .walking: return "figure.walk"
        case .auto: return "car.side"
        case .car: return "car.fill"
        case .publicTransport: return "bus.fill"
        }
    }
    
    var mkTransportType: MKDirectionsTransportType {
        switch self {
        case .walking: return .walking
        case .auto, .car: return .automobile
        case .publicTransport: return .transit
        }
    }
    
    var color: Color {
        switch self {
        case .walking: return AEGISColors.successGreen
        case .auto: return AEGISColors.warningOrange
        case .car: return AEGISColors.accentBlue
        case .publicTransport: return Color(hex: "A855F7")
        }
    }
}

// MARK: - Navigation State

enum NavigationState: Equatable {
    case idle
    case searchingDestination
    case destinationFound
    case selectingTransport
    case calculatingRoute
    case navigating
}

// MARK: - Safe Navigation ViewModel

@MainActor
class SafeNavigationViewModel: ObservableObject {
    @Published var searchText: String = ""
    @Published var safetyRating: Int = 98
    @Published var etaMinutes: Int = 0
    @Published var distanceText: String = ""
    @Published var navState: NavigationState = .idle
    @Published var selectedTransport: TransportMode = .car
    @Published var showTransportPicker: Bool = false
    @Published var riskAlertMessage: String = "High Risk Area Detected"
    @Published var showRiskAlert: Bool = true
    @Published var errorMessage: String?
    
    // Services
    private let mapNavigationService = MapNavigationService()
    private let safetyAnalyzer = RouteSafetyAnalyzer()
    private let etaManager = AdaptiveETAManager()
    let locationService = LocationService()
    let guardianSyncManager = GuardianSyncManager()
    private var cancellables = Set<AnyCancellable>()
    
    @Published var mapRegion = MKCoordinateRegion(
        center: AppConstants.defaultLocation,
        span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
    )
    
    // Destination
    @Published var destinationCoordinate: CLLocationCoordinate2D?
    @Published var destinationName: String = ""
    
    // Route
    @Published var route: MKRoute?
    @Published var routePolyline: MKPolyline?
    
    // Safety annotations
    @Published var safetyAnnotations: [SafetyMapAnnotation] = [
        SafetyMapAnnotation(
            coordinate: CLLocationCoordinate2D(latitude: 12.8200, longitude: 80.0400),
            type: .guardian,
            title: "Guardian Nearby"
        ),
        SafetyMapAnnotation(
            coordinate: CLLocationCoordinate2D(latitude: 12.8180, longitude: 80.0390),
            type: .dangerZone,
            title: "Risk Zone - Potheri Junction"
        ),
    ]
    
    private let geocoder = CLGeocoder()
    
    init() {
        locationService.requestPermission()
        locationService.startTracking()
        
        etaManager.$currentETA
            .receive(on: RunLoop.main)
            .sink { [weak self] newETA in
                if newETA > 0 {
                    self?.etaMinutes = Int(newETA / 60)
                }
            }
            .store(in: &cancellables)
            
        etaManager.$remainingDistance
            .receive(on: RunLoop.main)
            .sink { [weak self] dist in
                if dist > 0 {
                    let distanceKm = dist / 1000.0
                    self?.distanceText = distanceKm >= 1
                        ? String(format: "%.1f km", distanceKm)
                        : String(format: "%d m", Int(dist))
                }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Geocode Destination
    
    func searchDestination() {
        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        navState = .searchingDestination
        errorMessage = nil
        
        // Append "Chennai" to improve results if not present
        let query = searchText.lowercased().contains("chennai") ? searchText : "\(searchText), Chennai, Tamil Nadu, India"
        
        geocoder.geocodeAddressString(query) { [weak self] placemarks, error in
            DispatchQueue.main.async {
                guard let self = self else { return }
                
                if let error = error {
                    self.errorMessage = "Location not found: \(error.localizedDescription)"
                    self.navState = .idle
                    return
                }
                
                guard let placemark = placemarks?.first, let coordinate = placemark.location?.coordinate else {
                    self.errorMessage = "Could not find this destination"
                    self.navState = .idle
                    return
                }
                
                self.destinationCoordinate = coordinate
                self.destinationName = placemark.name ?? self.searchText
                self.navState = .destinationFound
                
                // Zoom to show both origin and destination
                self.fitMapToRoute(
                    from: AppConstants.defaultLocation,
                    to: coordinate
                )
            }
        }
    }
    
    // MARK: - Calculate Route
    
    func calculateRoute(transport: TransportMode) {
        guard let destination = destinationCoordinate else { return }
        
        selectedTransport = transport
        navState = .calculatingRoute
        showTransportPicker = false
        
        Task { @MainActor in
            do {
                let route = try await mapNavigationService.calculateGlobalRoute(
                    from: AppConstants.defaultLocation, // Or locationService.coordinate in real usage
                    to: destination,
                    transportType: transport.mkTransportType
                )
                
                let safetyAnalysis = safetyAnalyzer.analyzeRouteSafety(route: route)
                
                self.route = route
                self.routePolyline = route.polyline
                
                // Initial values, will be updated by AdaptiveETAManager
                self.etaMinutes = Int(safetyAnalysis.estimatedTravelTimeAdaptive / 60)
                let distanceKm = route.distance / 1000.0
                self.distanceText = distanceKm >= 1
                    ? String(format: "%.1f km", distanceKm)
                    : String(format: "%d m", Int(route.distance))
                    
                // Start live adaptive tracking and guardian sync
                self.etaManager.startTracking(route: route, locationService: self.locationService)
                self.guardianSyncManager.startTripSync(
                    destination: self.destinationName,
                    eta: self.etaMinutes,
                    contacts: EmergencyContact.defaultContacts
                )
                
                self.safetyRating = safetyAnalysis.overallScore
                
                self.navState = .navigating
                self.showRiskAlert = false
                
                // Fit map to the route
                self.fitMapToPolyline(route.polyline)
                
            } catch {
                if transport == .publicTransport {
                    // Fallback to car if transit fails globally
                    self.calculateRoute(transport: .car)
                } else {
                    self.errorMessage = "Route error: \(error.localizedDescription)"
                    self.navState = .destinationFound
                }
            }
        }
    }
    
    // MARK: - Stop Navigation
    
    func stopNavigation() {
        navState = .idle
        route = nil
        routePolyline = nil
        etaManager.stopTracking()
        guardianSyncManager.endTripSync()
        destinationCoordinate = nil
        destinationName = ""
        searchText = ""
        etaMinutes = 0
        distanceText = ""
        showRiskAlert = true
        mapRegion = MKCoordinateRegion(
            center: AppConstants.defaultLocation,
            span: MKCoordinateSpan(latitudeDelta: 0.08, longitudeDelta: 0.08)
        )
    }
    
    // MARK: - Handle Start Button
    
    func onStartTapped() {
        if navState == .idle || navState == .searchingDestination {
            searchDestination()
        } else if navState == .destinationFound {
            showTransportPicker = true
        }
    }
    
    // MARK: - Map Fitting
    
    func fitMapToRoute(from origin: CLLocationCoordinate2D, to dest: CLLocationCoordinate2D) {
        let minLat = min(origin.latitude, dest.latitude) - 0.01
        let maxLat = max(origin.latitude, dest.latitude) + 0.01
        let minLon = min(origin.longitude, dest.longitude) - 0.01
        let maxLon = max(origin.longitude, dest.longitude) + 0.01
        
        let center = CLLocationCoordinate2D(
            latitude: (minLat + maxLat) / 2,
            longitude: (minLon + maxLon) / 2
        )
        let span = MKCoordinateSpan(
            latitudeDelta: (maxLat - minLat) * 1.4,
            longitudeDelta: (maxLon - minLon) * 1.4
        )
        
        withAnimation {
            mapRegion = MKCoordinateRegion(center: center, span: span)
        }
    }
    
    func fitMapToPolyline(_ polyline: MKPolyline) {
        let rect = polyline.boundingMapRect
        let region = MKCoordinateRegion(rect.insetBy(dx: -rect.size.width * 0.3, dy: -rect.size.height * 0.3))
        withAnimation {
            mapRegion = region
        }
    }
    
    func zoomIn() {
        mapRegion.span.latitudeDelta *= 0.7
        mapRegion.span.longitudeDelta *= 0.7
    }
    
    func zoomOut() {
        mapRegion.span.latitudeDelta *= 1.3
        mapRegion.span.longitudeDelta *= 1.3
    }
    
    func centerOnUser() {
        mapRegion.center = AppConstants.defaultLocation
        mapRegion.span = MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    }
}

// MARK: - UIKit Map View with Route Overlay

struct RouteMapView: UIViewRepresentable {
    @Binding var region: MKCoordinateRegion
    var routePolyline: MKPolyline?
    var annotations: [SafetyMapAnnotation]
    var originCoordinate: CLLocationCoordinate2D
    var destinationCoordinate: CLLocationCoordinate2D?
    var routeColor: Color
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.overrideUserInterfaceStyle = .dark
        mapView.showsUserLocation = false
        mapView.pointOfInterestFilter = .excludingAll
        mapView.setRegion(region, animated: false)
        return mapView
    }
    
    func updateUIView(_ mapView: MKMapView, context: Context) {
        // Update region
        if !context.coordinator.isUserInteracting {
            mapView.setRegion(region, animated: true)
        }
        
        // Remove old overlays and annotations
        mapView.removeOverlays(mapView.overlays)
        mapView.removeAnnotations(mapView.annotations)
        
        // Add route polyline
        if let polyline = routePolyline {
            mapView.addOverlay(polyline, level: .aboveRoads)
        }
        
        // Add origin pin
        let originPin = MKPointAnnotation()
        originPin.coordinate = originCoordinate
        originPin.title = "Your Location"
        mapView.addAnnotation(originPin)
        
        // Add destination pin
        if let dest = destinationCoordinate {
            let destPin = MKPointAnnotation()
            destPin.coordinate = dest
            destPin.title = "Destination"
            mapView.addAnnotation(destPin)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(routeColor: routeColor)
    }
    
    class Coordinator: NSObject, MKMapViewDelegate {
        var routeColor: Color
        var isUserInteracting = false
        
        init(routeColor: Color) {
            self.routeColor = routeColor
        }
        
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = UIColor(routeColor)
                renderer.lineWidth = 5
                renderer.lineCap = .round
                renderer.lineJoin = .round
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }
        
        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard let pointAnnotation = annotation as? MKPointAnnotation else { return nil }
            
            let identifier = pointAnnotation.title == "Your Location" ? "origin" : "destination"
            var view = mapView.dequeueReusableAnnotationView(withIdentifier: identifier)
            
            if view == nil {
                view = MKAnnotationView(annotation: annotation, reuseIdentifier: identifier)
            } else {
                view?.annotation = annotation
            }
            
            // Create custom pin images
            let size: CGFloat = 32
            let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size))
            view?.image = renderer.image { ctx in
                let rect = CGRect(x: 4, y: 4, width: size - 8, height: size - 8)
                
                if identifier == "origin" {
                    // Blue circle for origin
                    UIColor(red: 0.29, green: 0.42, blue: 0.97, alpha: 1).setFill()
                    ctx.cgContext.fillEllipse(in: rect)
                    UIColor.white.setFill()
                    let innerRect = rect.insetBy(dx: 6, dy: 6)
                    ctx.cgContext.fillEllipse(in: innerRect)
                } else {
                    // Red circle for destination
                    UIColor(red: 1, green: 0.23, blue: 0.23, alpha: 1).setFill()
                    ctx.cgContext.fillEllipse(in: rect)
                    UIColor.white.setFill()
                    let innerRect = rect.insetBy(dx: 6, dy: 6)
                    ctx.cgContext.fillEllipse(in: innerRect)
                }
            }
            
            view?.canShowCallout = false
            return view
        }
    }
}

// MARK: - Safe Navigation View

struct SafeNavigationView: View {
    @StateObject private var viewModel = SafeNavigationViewModel()
    @EnvironmentObject var locationService: LocationService
    
    var body: some View {
        ZStack {
            // Map
            if viewModel.routePolyline != nil {
                // Use UIKit map for route drawing
                RouteMapView(
                    region: $viewModel.mapRegion,
                    routePolyline: viewModel.routePolyline,
                    annotations: viewModel.safetyAnnotations,
                    originCoordinate: AppConstants.defaultLocation,
                    destinationCoordinate: viewModel.destinationCoordinate,
                    routeColor: viewModel.selectedTransport.color
                )
                .ignoresSafeArea()
            } else {
                // Use SwiftUI Map when no route
                @State var cameraPosition: MapCameraPosition = .region(viewModel.mapRegion)
                
                Map(position: $cameraPosition) {
                    ForEach(viewModel.safetyAnnotations) { annotation in
                        Annotation(annotation.title, coordinate: annotation.coordinate) {
                            switch annotation.type {
                            case .guardian:
                                GuardianAnnotation()
                            case .dangerZone:
                                HeatmapAnnotation(riskLevel: .high, size: 60)
                            default:
                                SafetyPointAnnotation(type: .police)
                            }
                        }
                    }
                }
                .colorScheme(.dark)
                .ignoresSafeArea()
                .onChange(of: viewModel.mapRegion) { oldValue, newValue in
                    withAnimation {
                        cameraPosition = .region(newValue)
                    }
                }
            }
            
            // Overlay UI
            VStack(spacing: 0) {
                topBar
                searchBar
                Spacer()
                
                if viewModel.navState == .navigating {
                    liveNavigationPanel
                } else {
                    bottomContent
                }
            }
            
            // Risk alert badge
            if viewModel.showRiskAlert && viewModel.navState != .navigating {
                VStack {
                    Spacer().frame(height: 200)
                    HStack {
                        RiskAlertBadge(message: viewModel.riskAlertMessage)
                        Spacer()
                    }
                    .padding(.leading, AEGISSpacing.lg)
                    Spacer()
                }
            }
            
            // Zoom controls (not during nav)
            if viewModel.navState != .navigating {
                zoomControls
            }
            
            // Error banner
            if let error = viewModel.errorMessage {
                VStack {
                    Spacer().frame(height: 180)
                    Text(error)
                        .font(AEGISFonts.caption())
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(AEGISColors.dangerRed.opacity(0.9))
                        .cornerRadius(AEGISRadius.medium)
                    Spacer()
                }
                .onTapGesture { viewModel.errorMessage = nil }
                .onAppear {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        viewModel.errorMessage = nil
                    }
                }
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .fullScreenCover(isPresented: $viewModel.showTransportPicker) {
            TransportModePickerPage(viewModel: viewModel)
        }
    }
    
    // MARK: - Top Bar
    
    private var topBar: some View {
        HStack {
            HStack(spacing: AEGISSpacing.sm) {
                Image(systemName: "shield.checkered")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(AEGISColors.accentBlue)
                
                VStack(alignment: .leading, spacing: 0) {
                    Text("SAFEX")
                        .font(.system(size: 15, weight: .bold))
                        .tracking(0.5)
                        .foregroundColor(.white)
                    
                    Text(viewModel.navState == .navigating ? "LIVE NAVIGATION" : "TACTICAL NAVIGATION")
                        .font(.system(size: 9, weight: .bold))
                        .tracking(1)
                        .foregroundColor(viewModel.navState == .navigating ? AEGISColors.successGreen : AEGISColors.accentBlue)
                }
            }
            
            Spacer()
            
            if viewModel.navState == .navigating {
                // Live indicator
                HStack(spacing: 4) {
                    Circle()
                        .fill(AEGISColors.successGreen)
                        .frame(width: 8, height: 8)
                    Text("LIVE")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(AEGISColors.successGreen)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(AEGISColors.successGreen.opacity(0.15))
                .cornerRadius(AEGISRadius.pill)
            } else {
                Button(action: {}) {
                    Image(systemName: "gearshape.fill")
                        .font(.system(size: 18))
                        .foregroundColor(AEGISColors.textSecondary)
                        .frame(width: 40, height: 40)
                        .background(AEGISColors.cardBackground.opacity(0.9))
                        .cornerRadius(20)
                }
            }
        }
        .padding(.horizontal, AEGISSpacing.lg)
        .padding(.vertical, AEGISSpacing.sm)
        .background(
            LinearGradient(
                colors: [AEGISColors.backgroundPrimary, AEGISColors.backgroundPrimary.opacity(0.8), .clear],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    // MARK: - Search Bar
    
    private var searchBar: some View {
        HStack(spacing: AEGISSpacing.md) {
            Image(systemName: viewModel.navState == .navigating ? "mappin.circle.fill" : "magnifyingglass")
                .font(.system(size: 16))
                .foregroundColor(viewModel.navState == .navigating ? viewModel.selectedTransport.color : AEGISColors.textTertiary)
            
            if viewModel.navState == .navigating {
                VStack(alignment: .leading, spacing: 2) {
                    Text(viewModel.destinationName)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .lineLimit(1)
                    Text(viewModel.distanceText)
                        .font(.system(size: 11))
                        .foregroundColor(AEGISColors.textSecondary)
                }
                Spacer()
                Image(systemName: viewModel.selectedTransport.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(viewModel.selectedTransport.color)
            } else {
                TextField("Search destination...", text: $viewModel.searchText)
                    .font(AEGISFonts.subheadline())
                    .foregroundColor(.white)
                    .submitLabel(.search)
                    .onSubmit { viewModel.searchDestination() }
                
                if viewModel.navState == .searchingDestination {
                    ProgressView()
                        .tint(.white)
                        .scaleEffect(0.8)
                } else {
                    Button(action: { viewModel.searchDestination() }) {
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(viewModel.searchText.isEmpty ? AEGISColors.textTertiary : AEGISColors.accentBlue)
                    }
                    .disabled(viewModel.searchText.isEmpty)
                }
            }
        }
        .padding(.horizontal, AEGISSpacing.lg)
        .padding(.vertical, AEGISSpacing.md)
        .background(AEGISColors.cardBackground.opacity(0.95))
        .cornerRadius(AEGISRadius.large)
        .overlay(
            RoundedRectangle(cornerRadius: AEGISRadius.large)
                .stroke(
                    viewModel.navState == .navigating
                    ? viewModel.selectedTransport.color.opacity(0.4)
                    : AEGISColors.cardBorder,
                    lineWidth: 1
                )
        )
        .padding(.horizontal, AEGISSpacing.lg)
    }
    
    // MARK: - Zoom Controls
    
    private var zoomControls: some View {
        VStack {
            Spacer().frame(height: 300)
            HStack {
                Spacer()
                VStack(spacing: AEGISSpacing.sm) {
                    mapControlButton(icon: "plus") { viewModel.zoomIn() }
                    mapControlButton(icon: "minus") { viewModel.zoomOut() }
                    Spacer().frame(height: AEGISSpacing.xl)
                    Button(action: { viewModel.centerOnUser() }) {
                        Image(systemName: "location.fill")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(AEGISColors.accentBlue)
                            .frame(width: 44, height: 44)
                            .background(AEGISColors.cardBackground.opacity(0.9))
                            .cornerRadius(AEGISRadius.medium)
                            .overlay(
                                RoundedRectangle(cornerRadius: AEGISRadius.medium)
                                    .stroke(AEGISColors.accentBlue.opacity(0.3), lineWidth: 1)
                            )
                    }
                }
                .padding(.trailing, AEGISSpacing.lg)
            }
            Spacer()
        }
    }
    
    private func mapControlButton(icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 44, height: 44)
                .background(AEGISColors.cardBackground.opacity(0.9))
                .cornerRadius(AEGISRadius.medium)
                .overlay(
                    RoundedRectangle(cornerRadius: AEGISRadius.medium)
                        .stroke(AEGISColors.cardBorder, lineWidth: 1)
                )
        }
    }
    
    // MARK: - Bottom Content (Idle/Destination Found)
    
    private var bottomContent: some View {
        VStack(spacing: AEGISSpacing.md) {
            if viewModel.navState == .destinationFound {
                // Destination info card
                Button(action: {
                    viewModel.onStartTapped()
                }) {
                    HStack(spacing: AEGISSpacing.md) {
                        Image(systemName: "mappin.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(AEGISColors.dangerRed)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text(viewModel.destinationName)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.white)
                                .lineLimit(1)
                                .multilineTextAlignment(.leading)
                            
                            Text("Tap here to select transport mode")
                                .font(AEGISFonts.caption())
                                .foregroundColor(AEGISColors.textSecondary)
                                .multilineTextAlignment(.leading)
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(AEGISColors.accentBlue)
                    }
                    .padding(AEGISSpacing.lg)
                    .background(AEGISColors.cardBackground)
                    .cornerRadius(AEGISRadius.large)
                    .overlay(
                        RoundedRectangle(cornerRadius: AEGISRadius.large)
                            .stroke(AEGISColors.accentBlue.opacity(0.3), lineWidth: 1)
                    )
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            if viewModel.navState == .calculatingRoute {
                HStack(spacing: AEGISSpacing.md) {
                    ProgressView()
                        .tint(AEGISColors.accentBlue)
                    Text("Calculating safest route...")
                        .font(AEGISFonts.subheadline())
                        .foregroundColor(AEGISColors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(AEGISSpacing.lg)
                .background(AEGISColors.cardBackground)
                .cornerRadius(AEGISRadius.large)
            }
            
            // Metric cards (only when destination found or idle with a search)
            if viewModel.navState == .idle || viewModel.navState == .destinationFound {
                HStack(spacing: AEGISSpacing.md) {
                    SafetyMetricCard(
                        icon: "checkmark.shield.fill",
                        iconColor: AEGISColors.successGreen,
                        label: "Safety Rating",
                        value: "\(viewModel.safetyRating)%",
                        unit: "Secure",
                        unitColor: AEGISColors.successGreen
                    )
                    
                    SafetyMetricCard(
                        icon: "clock.fill",
                        iconColor: AEGISColors.accentBlue,
                        label: "ETA",
                        value: viewModel.etaMinutes > 0 ? "\(viewModel.etaMinutes)" : "--",
                        unit: viewModel.etaMinutes > 0 ? "mins away" : "Enter destination"
                    )
                }
            }
            
            // Start button
            PrimaryActionButton(
                title: viewModel.navState == .destinationFound ? "Choose Transport & Start" : "Start Safe Trip",
                icon: viewModel.navState == .destinationFound ? "arrow.triangle.turn.up.right.diamond.fill" : "arrowtriangle.up.fill",
                isLoading: viewModel.navState == .searchingDestination || viewModel.navState == .calculatingRoute
            ) {
                viewModel.onStartTapped()
            }
            .padding(.bottom, AEGISSpacing.xl)
        }
        .padding(.horizontal, AEGISSpacing.lg)
        .padding(.top, AEGISSpacing.md)
        .background(
            LinearGradient(
                colors: [.clear, AEGISColors.backgroundPrimary.opacity(0.9), AEGISColors.backgroundPrimary],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
    
    // MARK: - Live Navigation Panel
    
    private var liveNavigationPanel: some View {
        VStack(spacing: AEGISSpacing.md) {
            // Route info bar
            HStack(spacing: AEGISSpacing.lg) {
                // Transport badge
                HStack(spacing: 6) {
                    Image(systemName: viewModel.selectedTransport.icon)
                        .font(.system(size: 14, weight: .semibold))
                    Text(viewModel.selectedTransport.rawValue)
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundColor(viewModel.selectedTransport.color)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(viewModel.selectedTransport.color.opacity(0.15))
                .cornerRadius(AEGISRadius.pill)
                
                Spacer()
                
                // Safety badge
                HStack(spacing: 4) {
                    Image(systemName: "shield.checkered")
                        .font(.system(size: 12))
                    Text("\(viewModel.safetyRating)% Safe")
                        .font(.system(size: 13, weight: .semibold))
                }
                .foregroundColor(AEGISColors.successGreen)
            }
            
            // Main stats
            HStack(spacing: 0) {
                // ETA
                VStack(spacing: 4) {
                    Text("\(viewModel.etaMinutes)")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.white)
                    Text("MINS")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(1)
                        .foregroundColor(AEGISColors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                
                // Divider
                Rectangle()
                    .fill(AEGISColors.cardBorder)
                    .frame(width: 1, height: 50)
                
                // Distance
                VStack(spacing: 4) {
                    Text(viewModel.distanceText)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    Text("DISTANCE")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(1)
                        .foregroundColor(AEGISColors.textSecondary)
                }
                .frame(maxWidth: .infinity)
                
                // Divider
                Rectangle()
                    .fill(AEGISColors.cardBorder)
                    .frame(width: 1, height: 50)
                
                // Safety
                VStack(spacing: 4) {
                    Text("\(viewModel.safetyRating)%")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(AEGISColors.successGreen)
                    Text("SAFETY")
                        .font(.system(size: 11, weight: .bold))
                        .tracking(1)
                        .foregroundColor(AEGISColors.textSecondary)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(AEGISSpacing.lg)
            .background(AEGISColors.cardBackground)
            .cornerRadius(AEGISRadius.large)
            .overlay(
                RoundedRectangle(cornerRadius: AEGISRadius.large)
                    .stroke(AEGISColors.cardBorder, lineWidth: 1)
            )
            
            // End Trip button
            Button(action: { viewModel.stopNavigation() }) {
                HStack(spacing: AEGISSpacing.sm) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 18, weight: .semibold))
                    Text("End Trip")
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(
                    LinearGradient(
                        colors: [AEGISColors.dangerRed, AEGISColors.dangerRedDark],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(AEGISRadius.large)
            }
            .padding(.bottom, AEGISSpacing.xl)
        }
        .padding(.horizontal, AEGISSpacing.lg)
        .padding(.top, AEGISSpacing.md)
        .background(
            LinearGradient(
                colors: [.clear, AEGISColors.backgroundPrimary.opacity(0.95), AEGISColors.backgroundPrimary],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}

// MARK: - Transport Mode Picker Full Page

struct TransportModePickerPage: View {
    @ObservedObject var viewModel: SafeNavigationViewModel
    @Environment(\.dismiss) var dismiss
    @State private var selected: TransportMode? = nil
    @State private var appeared = false
    
    @State private var pickerMapRegion: MKCoordinateRegion = MKCoordinateRegion(
        center: AppConstants.defaultLocation,
        span: MKCoordinateSpan(latitudeDelta: 0.04, longitudeDelta: 0.04)
    )
    
    var body: some View {
        ZStack {
            AEGISColors.backgroundPrimary.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: AEGISSpacing.lg) {
                    // Back button + Title
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(width: 40, height: 40)
                                .background(AEGISColors.cardBackground)
                                .cornerRadius(20)
                        }
                        Spacer()
                        VStack(spacing: 2) {
                            Text("Route Planning")
                                .font(.system(size: 17, weight: .bold))
                                .foregroundColor(.white)
                            Text("SAFEX NAVIGATION")
                                .font(.system(size: 9, weight: .bold))
                                .tracking(1)
                                .foregroundColor(AEGISColors.accentBlue)
                        }
                        Spacer()
                        // Placeholder for symmetry
                        Color.clear.frame(width: 40, height: 40)
                    }
                    .padding(.top, 8)
                    
                    // Mini Map showing origin → destination
                    ZStack(alignment: .bottomLeading) {
                        Map(initialPosition: .region(pickerMapRegion))
                            .frame(height: 200)
                            .cornerRadius(AEGISRadius.large)
                            .allowsHitTesting(false)
                            .colorScheme(.dark)
                        
                        // Origin → Destination overlay
                        HStack(spacing: 8) {
                            VStack(spacing: 2) {
                                Circle().fill(AEGISColors.successGreen).frame(width: 8, height: 8)
                                Rectangle().fill(AEGISColors.textTertiary).frame(width: 1, height: 20)
                                Circle().fill(AEGISColors.dangerRed).frame(width: 8, height: 8)
                            }
                            VStack(alignment: .leading, spacing: 14) {
                                Text("SRMIST KTR Campus")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(.white)
                                Text(viewModel.destinationName)
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                        }
                        .padding(10)
                        .background(AEGISColors.cardBackground.opacity(0.9))
                        .cornerRadius(AEGISRadius.medium)
                        .padding(10)
                    }
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                    .animation(.easeOut(duration: 0.4), value: appeared)
                    
                    // Select Transport Mode header
                    VStack(spacing: AEGISSpacing.sm) {
                        Image(systemName: "arrow.triangle.turn.up.right.diamond.fill")
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundColor(AEGISColors.accentBlue)
                        
                        Text("Select Mode of Transport")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("Choose how you will travel to \(viewModel.destinationName)")
                            .font(.system(size: 12))
                            .foregroundColor(AEGISColors.textSecondary)
                            .multilineTextAlignment(.center)
                    }
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.4).delay(0.1), value: appeared)
                    
                    // Transport options grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: AEGISSpacing.md) {
                        ForEach(TransportMode.allCases) { mode in
                            Button(action: {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    selected = mode
                                }
                            }) {
                                let isSelected = selected == mode
                                
                                VStack(spacing: AEGISSpacing.md) {
                                    ZStack(alignment: .topTrailing) {
                                        Image(systemName: mode.icon)
                                            .font(.system(size: 30, weight: .semibold))
                                            .foregroundColor(isSelected ? mode.color : mode.color.opacity(0.5))
                                            .frame(maxWidth: .infinity)
                                        
                                        if isSelected {
                                            Image(systemName: "checkmark.circle.fill")
                                                .font(.system(size: 18))
                                                .foregroundColor(mode.color)
                                                .transition(.scale.combined(with: .opacity))
                                        }
                                    }
                                    
                                    Text(mode.rawValue)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundColor(isSelected ? .white : AEGISColors.textSecondary)
                                        .multilineTextAlignment(.center)
                                }
                                .padding(.vertical, AEGISSpacing.xl)
                                .frame(maxWidth: .infinity)
                                .background(isSelected ? mode.color.opacity(0.12) : AEGISColors.cardBackground)
                                .cornerRadius(AEGISRadius.large)
                                .overlay(
                                    RoundedRectangle(cornerRadius: AEGISRadius.large)
                                        .stroke(isSelected ? mode.color : AEGISColors.cardBorder, lineWidth: isSelected ? 2 : 1)
                                )
                                .scaleEffect(isSelected ? 1.04 : 1.0)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 20)
                    .animation(.easeOut(duration: 0.4).delay(0.2), value: appeared)
                    
                    // Safety info
                    HStack(spacing: AEGISSpacing.md) {
                        Image(systemName: "shield.checkered")
                            .font(.system(size: 16))
                            .foregroundColor(AEGISColors.successGreen)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("AI Route Safety Analysis")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundColor(.white)
                            Text("AEGIS will analyze the safest route for your selected transport mode")
                                .font(.system(size: 11))
                                .foregroundColor(AEGISColors.textTertiary)
                        }
                        Spacer()
                    }
                    .padding(AEGISSpacing.lg)
                    .background(AEGISColors.successGreen.opacity(0.06))
                    .cornerRadius(AEGISRadius.large)
                    .overlay(RoundedRectangle(cornerRadius: AEGISRadius.large).stroke(AEGISColors.successGreen.opacity(0.2), lineWidth: 1))
                    .opacity(appeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.4).delay(0.3), value: appeared)
                    
                    // Continue button
                    Button(action: {
                        if let mode = selected {
                            viewModel.calculateRoute(transport: mode)
                            dismiss()
                        }
                    }) {
                        HStack(spacing: AEGISSpacing.sm) {
                            Image(systemName: "location.fill")
                                .font(.system(size: 16, weight: .semibold))
                            Text("Start Navigation")
                                .font(.system(size: 16, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(
                            Group {
                                if let mode = selected {
                                    LinearGradient(colors: [mode.color, mode.color.opacity(0.7)], startPoint: .leading, endPoint: .trailing)
                                } else {
                                    LinearGradient(colors: [AEGISColors.cardBackgroundLight, AEGISColors.cardBackgroundLight], startPoint: .leading, endPoint: .trailing)
                                }
                            }
                        )
                        .cornerRadius(AEGISRadius.large)
                        .opacity(selected == nil ? 0.4 : 1.0)
                        .shadow(color: selected?.color.opacity(0.3) ?? .clear, radius: 10, y: 4)
                    }
                    .disabled(selected == nil)
                    
                    Spacer().frame(height: 30)
                }
                .padding(.horizontal, AEGISSpacing.lg)
            }
        }
        .onAppear {
            if let dest = viewModel.destinationCoordinate {
                let centerLat = (AppConstants.defaultLocation.latitude + dest.latitude) / 2
                let centerLon = (AppConstants.defaultLocation.longitude + dest.longitude) / 2
                let spanLat = abs(AppConstants.defaultLocation.latitude - dest.latitude) * 1.6
                let spanLon = abs(AppConstants.defaultLocation.longitude - dest.longitude) * 1.6
                pickerMapRegion = MKCoordinateRegion(
                    center: CLLocationCoordinate2D(latitude: centerLat, longitude: centerLon),
                    span: MKCoordinateSpan(latitudeDelta: max(spanLat, 0.02), longitudeDelta: max(spanLon, 0.02))
                )
            }
            withAnimation { appeared = true }
        }
    }
}

extension MKCoordinateRegion: Equatable {
    public static func == (lhs: MKCoordinateRegion, rhs: MKCoordinateRegion) -> Bool {
        return lhs.center.latitude == rhs.center.latitude &&
            lhs.center.longitude == rhs.center.longitude &&
            lhs.span.latitudeDelta == rhs.span.latitudeDelta &&
            lhs.span.longitudeDelta == rhs.span.longitudeDelta
    }
}
