import SwiftUI

@main
struct LucknowWaterBowlApp: App {
    @StateObject private var authService = AuthService.shared

    var body: some Scene {
        WindowGroup {
            if authService.isLoggedIn {
                ContentView(authService: authService)
                    .tint(Color.theme.primary)
            } else {
                LoginView(authService: authService)
                    .tint(Color.theme.primary)
            }
        }
    }
}

extension Color {
    enum theme {
        static let primary = Color(red: 0.06, green: 0.45, blue: 0.55)
        static let secondary = Color(red: 0.18, green: 0.62, blue: 0.42)
        static let accent = Color(red: 0.30, green: 0.75, blue: 0.85)
        static let backgroundTop = Color(red: 0.93, green: 0.97, blue: 0.98)
        static let backgroundBottom = Color(red: 0.85, green: 0.94, blue: 0.92)
        static let cardBackground = Color.white
        static let textPrimary = Color(red: 0.12, green: 0.16, blue: 0.20)
        static let textSecondary = Color(red: 0.45, green: 0.50, blue: 0.55)
        static let destructive = Color(red: 0.85, green: 0.25, blue: 0.25)
        static let success = Color(red: 0.18, green: 0.70, blue: 0.35)
        static let warning = Color(red: 0.90, green: 0.65, blue: 0.15)
    }
}
