import Foundation

struct Distribution: Codable, Identifiable {
    let id: Int
    let name: String?
    let contact: String?
    let description: String?
    let latitude: Double?
    let longitude: Double?
    let address: String?
    let driveId: Int?
    let waterBowlPhotoUrl: String?
    let ownerPhotoUrl: String?
    let createdAt: String?

    enum CodingKeys: String, CodingKey {
        case id, name, contact, description, latitude, longitude, address
        case driveId = "drive_id"
        case waterBowlPhotoUrl = "water_bowl_photo_url"
        case ownerPhotoUrl = "owner_photo_url"
        case createdAt = "created_at"
    }

    var displayDate: String {
        guard let createdAt else { return "Unknown" }
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let fallbackFormatter = ISO8601DateFormatter()

        let date = isoFormatter.date(from: createdAt) ?? fallbackFormatter.date(from: createdAt)
        if let date {
            let displayFormatter = DateFormatter()
            displayFormatter.dateStyle = .medium
            displayFormatter.timeStyle = .short
            return displayFormatter.string(from: date)
        }
        return createdAt
    }

    var fullPhotoURL: URL? {
        guard let waterBowlPhotoUrl else { return nil }
        if waterBowlPhotoUrl.hasPrefix("http") {
            return URL(string: waterBowlPhotoUrl)
        }
        let base = AppConfig.baseURL.replacingOccurrences(of: "/api/v1", with: "")
        return URL(string: "\(base)\(waterBowlPhotoUrl)")
    }

    var fullOwnerPhotoURL: URL? {
        guard let ownerPhotoUrl else { return nil }
        if ownerPhotoUrl.hasPrefix("http") {
            return URL(string: ownerPhotoUrl)
        }
        let base = AppConfig.baseURL.replacingOccurrences(of: "/api/v1", with: "")
        return URL(string: "\(base)\(ownerPhotoUrl)")
    }
}

struct Stats: Codable {
    let totalDrives: Int
    let totalDistributions: Int
    let totalAddresses: Int
    let recentDistributions: [Distribution]?

    enum CodingKeys: String, CodingKey {
        case totalDrives = "total_drives"
        case totalDistributions = "total_distributions"
        case totalAddresses = "total_addresses"
        case recentDistributions = "recent_distributions"
    }
}
