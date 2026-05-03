import Foundation
import UIKit

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(Int, String?)
    case decodingError(Error)
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid server response"
        case .serverError(let code, let message):
            return message ?? "Server error (\(code))"
        case .decodingError(let error):
            return "Data error: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}

actor APIService {
    static let shared = APIService()
    private let session: URLSession
    private let decoder: JSONDecoder

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        self.session = URLSession(configuration: config)
        self.decoder = JSONDecoder()
    }

    private var baseURL: String { AppConfig.baseURL }

    // MARK: - Generic Request Helpers

    private func request<T: Decodable>(
        _ method: String,
        path: String,
        body: (any Encodable)? = nil,
        queryItems: [URLQueryItem]? = nil
    ) async throws -> T {
        guard var components = URLComponents(string: "\(baseURL)\(path)") else {
            throw APIError.invalidURL
        }
        components.queryItems = queryItems

        guard let url = components.url else {
            throw APIError.invalidURL
        }

        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = method

        if let token = await AuthService.shared.token {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        if let body {
            urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
            urlRequest.httpBody = try JSONEncoder().encode(body)
        }

        return try await execute(urlRequest)
    }

    private func execute<T: Decodable>(_ request: URLRequest) async throws -> T {
        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.networkError(error)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            let message = String(data: data, encoding: .utf8)
            throw APIError.serverError(httpResponse.statusCode, message)
        }

        if data.isEmpty || httpResponse.statusCode == 204, let empty = EmptyResponse() as? T {
            return empty
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }

    // MARK: - Stats

    func fetchStats() async throws -> Stats {
        try await request("GET", path: "/stats")
    }

    // MARK: - Drives

    func fetchDrives() async throws -> [Drive] {
        try await request("GET", path: "/drives/")
    }

    func fetchDrive(id: Int) async throws -> Drive {
        try await request("GET", path: "/drives/\(id)")
    }

    func createDrive(_ drive: CreateDriveRequest) async throws -> Drive {
        try await request("POST", path: "/drives/", body: drive)
    }

    // MARK: - Distributions

    func fetchDistributions() async throws -> [Distribution] {
        try await request("GET", path: "/distributions/")
    }

    func recordDistribution(
        name: String,
        contact: String,
        description: String,
        latitude: Double,
        longitude: Double,
        address: String,
        driveId: Int?,
        waterBowlPhoto: UIImage?,
        ownerPhoto: UIImage?
    ) async throws -> Distribution {
        guard let url = URL(string: "\(baseURL)/distributions/") else {
            throw APIError.invalidURL
        }

        let boundary = UUID().uuidString
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue(
            "multipart/form-data; boundary=\(boundary)",
            forHTTPHeaderField: "Content-Type"
        )

        if let token = await AuthService.shared.token {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        var body = Data()

        func appendField(_ name: String, _ value: String) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n".data(using: .utf8)!)
            body.append("\(value)\r\n".data(using: .utf8)!)
        }

        appendField("name", name)
        appendField("contact", contact)
        appendField("description", description)
        appendField("latitude", String(latitude))
        appendField("longitude", String(longitude))
        appendField("address", address)
        if let driveId {
            appendField("drive_id", String(driveId))
        }

        if let waterBowlPhoto, let imageData = waterBowlPhoto.jpegData(compressionQuality: 0.8) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"water_bowl_photo\"; filename=\"water_bowl.jpg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            body.append(imageData)
            body.append("\r\n".data(using: .utf8)!)
        }

        if let ownerPhoto, let imageData = ownerPhoto.jpegData(compressionQuality: 0.8) {
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"owner_photo\"; filename=\"owner.jpg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            body.append(imageData)
            body.append("\r\n".data(using: .utf8)!)
        }

        body.append("--\(boundary)--\r\n".data(using: .utf8)!)
        urlRequest.httpBody = body

        return try await execute(urlRequest)
    }

    // MARK: - Geocoding & Routing

    func geocodeAddresses(_ addresses: [String]) async throws -> [GeocodedAddress] {
        let req = GeocodeRequest(addresses: addresses)
        return try await request("POST", path: "/geocode", body: req)
    }

    func optimizeRoute(
        start: CLLocationCoordinate2D,
        destinations: [CLLocationCoordinate2D]
    ) async throws -> OptimizedRoute {
        let req = RouteOptimizeRequest(
            start: Coordinate(from: start),
            destinations: destinations.map { Coordinate(from: $0) }
        )
        return try await request("POST", path: "/optimize-route", body: req)
    }

    // MARK: - Admin

    func adminGetUsers() async throws -> [UserModel] {
        try await request("GET", path: "/admin/users")
    }

    func adminCreateUser(email: String, fullName: String, password: String) async throws -> UserModel {
        try await request("POST", path: "/admin/users", body: SignupRequest(email: email, fullName: fullName, password: password))
    }

    func adminUpdateUser(userId: String, updates: UserUpdateRequest) async throws -> UserModel {
        try await request("PATCH", path: "/admin/users/\(userId)", body: updates)
    }

    func adminDeleteUser(userId: String) async throws {
        let _: EmptyResponse = try await request("DELETE", path: "/admin/users/\(userId)")
    }

    func adminDeleteDrive(driveId: String) async throws {
        let _: EmptyResponse = try await request("DELETE", path: "/admin/drives/\(driveId)")
    }

    func adminDeleteDistribution(distId: String) async throws {
        let _: EmptyResponse = try await request("DELETE", path: "/admin/distributions/\(distId)")
    }

    // MARK: - Image Loading

    nonisolated func loadImage(from url: URL) async -> UIImage? {
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            return UIImage(data: data)
        } catch {
            return nil
        }
    }
}

struct EmptyResponse: Decodable {}

import CoreLocation
