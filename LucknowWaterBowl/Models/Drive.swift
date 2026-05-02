import Foundation

struct Drive: Codable, Identifiable, Hashable {
    let id: Int
    let name: String
    let date: String
    let description: String?
    let addresses: [String]?
    let status: String?
    let createdAt: String?
    let distributionCount: Int?

    enum CodingKeys: String, CodingKey {
        case id, name, date, description, addresses, status
        case createdAt = "created_at"
        case distributionCount = "distribution_count"
    }

    var displayDate: String {
        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withFullDate]
        if let parsedDate = isoFormatter.date(from: date) {
            let displayFormatter = DateFormatter()
            displayFormatter.dateStyle = .medium
            return displayFormatter.string(from: parsedDate)
        }
        return date
    }

    var statusColor: String {
        switch status?.lowercased() {
        case "active": return "green"
        case "completed": return "blue"
        case "planned": return "orange"
        default: return "gray"
        }
    }
}

struct CreateDriveRequest: Codable {
    let name: String
    let date: String
    let description: String?
    let addresses: [String]?
}
