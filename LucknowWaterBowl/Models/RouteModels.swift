import Foundation
import CoreLocation

struct GeocodedAddress: Codable, Identifiable {
    let address: String
    let latitude: Double
    let longitude: Double

    var id: String { address }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct GeocodeRequest: Codable {
    let addresses: [String]
}

struct RouteOptimizeRequest: Codable {
    let start: Coordinate
    let destinations: [Coordinate]
}

struct Coordinate: Codable {
    let lat: Double
    let lng: Double

    init(lat: Double, lng: Double) {
        self.lat = lat
        self.lng = lng
    }

    init(from coordinate: CLLocationCoordinate2D) {
        self.lat = coordinate.latitude
        self.lng = coordinate.longitude
    }
}

struct OptimizedRoute: Codable {
    let orderedDestinations: [Coordinate]?
    let totalDistance: Double?
    let estimatedTime: Double?
    let waypoints: [RouteWaypoint]?

    enum CodingKeys: String, CodingKey {
        case orderedDestinations = "ordered_destinations"
        case totalDistance = "total_distance"
        case estimatedTime = "estimated_time"
        case waypoints
    }
}

struct RouteWaypoint: Codable, Identifiable {
    let lat: Double
    let lng: Double
    let order: Int?
    let address: String?

    var id: String { "\(lat),\(lng)" }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: lat, longitude: lng)
    }
}
