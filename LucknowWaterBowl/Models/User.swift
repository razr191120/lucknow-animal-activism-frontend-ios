import Foundation

struct UserModel: Codable, Identifiable, Hashable {
    let id: String
    let email: String
    let fullName: String
    let role: String
    let isActive: Bool
    let createdAt: String?
    let updatedAt: String?

    var isAdmin: Bool { role == "admin" }

    enum CodingKeys: String, CodingKey {
        case id, email, role
        case fullName = "full_name"
        case isActive = "is_active"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct LoginRequest: Codable {
    let email: String
    let password: String
}

struct SignupRequest: Codable {
    let email: String
    let fullName: String
    let password: String

    enum CodingKeys: String, CodingKey {
        case email, password
        case fullName = "full_name"
    }
}

struct TokenResponse: Codable {
    let accessToken: String
    let tokenType: String
    let user: UserModel

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
        case user
    }
}

struct UserUpdateRequest: Codable {
    var fullName: String?
    var email: String?
    var role: String?
    var isActive: Bool?

    enum CodingKeys: String, CodingKey {
        case email, role
        case fullName = "full_name"
        case isActive = "is_active"
    }
}

struct PasswordResetRequest: Codable {
    let newPassword: String

    enum CodingKeys: String, CodingKey {
        case newPassword = "new_password"
    }
}
