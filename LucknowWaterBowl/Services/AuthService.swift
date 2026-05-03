import Foundation

@MainActor
final class AuthService: ObservableObject {
    static let shared = AuthService()

    @Published var currentUser: UserModel?
    @Published var token: String?
    @Published var isLoading = false

    var isLoggedIn: Bool { token != nil && currentUser != nil }
    var isAdmin: Bool { currentUser?.isAdmin == true }

    private let defaults = UserDefaults.standard
    private let tokenKey = "auth_token"
    private let userKey = "auth_user"

    private init() {
        token = defaults.string(forKey: tokenKey)
        if let data = defaults.data(forKey: userKey) {
            currentUser = try? JSONDecoder().decode(UserModel.self, from: data)
        }
    }

    func login(email: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }

        guard let url = URL(string: "\(AppConfig.baseURL)/auth/login") else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(LoginRequest(email: email, password: password))

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }

        if http.statusCode == 401 {
            throw APIError.serverError(401, "Invalid email or password")
        }
        guard (200...299).contains(http.statusCode) else {
            let msg = String(data: data, encoding: .utf8)
            throw APIError.serverError(http.statusCode, msg)
        }

        let tokenResponse = try JSONDecoder().decode(TokenResponse.self, from: data)
        setAuth(token: tokenResponse.accessToken, user: tokenResponse.user)
    }

    func signup(email: String, fullName: String, password: String) async throws {
        isLoading = true
        defer { isLoading = false }

        guard let url = URL(string: "\(AppConfig.baseURL)/auth/signup") else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(SignupRequest(email: email, fullName: fullName, password: password))

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200...299).contains(http.statusCode) else {
            let msg = String(data: data, encoding: .utf8)
            throw APIError.serverError(http.statusCode, msg)
        }

        let tokenResponse = try JSONDecoder().decode(TokenResponse.self, from: data)
        setAuth(token: tokenResponse.accessToken, user: tokenResponse.user)
    }

    func logout() {
        token = nil
        currentUser = nil
        defaults.removeObject(forKey: tokenKey)
        defaults.removeObject(forKey: userKey)
    }

    private func setAuth(token: String, user: UserModel) {
        self.token = token
        self.currentUser = user
        defaults.set(token, forKey: tokenKey)
        if let data = try? JSONEncoder().encode(user) {
            defaults.set(data, forKey: userKey)
        }
    }
}
