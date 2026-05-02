import Foundation
import CoreLocation
import MapKit

@MainActor
final class RouteViewModel: ObservableObject {
    @Published var addressInput = ""
    @Published var addresses: [String] = []
    @Published var geocodedAddresses: [GeocodedAddress] = []
    @Published var optimizedRoute: OptimizedRoute?
    @Published var isGeocoding = false
    @Published var isOptimizing = false
    @Published var errorMessage: String?
    @Published var mapRegion = MKCoordinateRegion(
        center: LocationService.lucknowCenter,
        span: MKCoordinateSpan(latitudeDelta: 0.15, longitudeDelta: 0.15)
    )

    let locationService = LocationService()

    func addAddress() {
        let trimmed = addressInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        addresses.append(trimmed)
        addressInput = ""
    }

    func removeAddress(at offsets: IndexSet) {
        addresses.remove(atOffsets: offsets)
    }

    func geocodeAllAddresses() async {
        guard !addresses.isEmpty else {
            errorMessage = "Add at least one address"
            return
        }

        isGeocoding = true
        errorMessage = nil

        do {
            geocodedAddresses = try await APIService.shared.geocodeAddresses(addresses)
            fitMapToLocations()
        } catch {
            errorMessage = error.localizedDescription
        }

        isGeocoding = false
    }

    func optimizeRoute() async {
        guard geocodedAddresses.count >= 2 else {
            errorMessage = "Need at least 2 geocoded addresses to optimize"
            return
        }

        isOptimizing = true
        errorMessage = nil

        let start = locationService.currentLocation ?? LocationService.lucknowCenter
        let destinations = geocodedAddresses.map { $0.coordinate }

        do {
            optimizedRoute = try await APIService.shared.optimizeRoute(
                start: start,
                destinations: destinations
            )
        } catch {
            errorMessage = error.localizedDescription
        }

        isOptimizing = false
    }

    func loadAddressesFromDrive(_ drive: Drive) {
        if let driveAddresses = drive.addresses {
            addresses = driveAddresses
        }
    }

    private func fitMapToLocations() {
        guard !geocodedAddresses.isEmpty else { return }

        let coordinates = geocodedAddresses.map { $0.coordinate }
        let lats = coordinates.map(\.latitude)
        let lngs = coordinates.map(\.longitude)

        let center = CLLocationCoordinate2D(
            latitude: (lats.min()! + lats.max()!) / 2,
            longitude: (lngs.min()! + lngs.max()!) / 2
        )

        let span = MKCoordinateSpan(
            latitudeDelta: max((lats.max()! - lats.min()!) * 1.4, 0.02),
            longitudeDelta: max((lngs.max()! - lngs.min()!) * 1.4, 0.02)
        )

        mapRegion = MKCoordinateRegion(center: center, span: span)
    }
}
