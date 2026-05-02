import Foundation

enum AppConfig {
    #if DEBUG
    static let baseURL = "http://localhost:8000/api/v1"
    #else
    static let baseURL = "https://your-production-server.com/api/v1"
    #endif

    static let appName = "Lucknow Water Bowl"
    static let appTagline = "Hydrating Lucknow's Street Animals"
}
