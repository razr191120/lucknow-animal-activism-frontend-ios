import SwiftUI

struct LoginView: View {
    @ObservedObject var authService: AuthService
    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?
    @State private var showSignup = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    Spacer().frame(height: 40)

                    Image(systemName: "drop.fill")
                        .font(.system(size: 56))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.theme.primary, Color.theme.accent],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )

                    Text("Welcome Back")
                        .font(.title.bold())
                        .foregroundColor(Color.theme.textPrimary)

                    Text("Sign in to Lucknow Water Bowl Drive")
                        .font(.subheadline)
                        .foregroundColor(Color.theme.textSecondary)

                    VStack(spacing: 16) {
                        if let error = errorMessage {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(Color.theme.destructive)
                                .padding(10)
                                .background(Color.theme.destructive.opacity(0.1))
                                .cornerRadius(8)
                        }

                        ThemedTextField(placeholder: "Email", text: $email, icon: "envelope")
                        SecureThemedField(placeholder: "Password", text: $password, icon: "lock")

                        Button {
                            Task {
                                errorMessage = nil
                                do {
                                    try await authService.login(email: email, password: password)
                                } catch {
                                    errorMessage = error.localizedDescription
                                }
                            }
                        } label: {
                            HStack {
                                if authService.isLoading {
                                    ProgressView().tint(.white)
                                } else {
                                    Text("Sign In").fontWeight(.semibold)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .foregroundColor(.white)
                            .background(
                                LinearGradient(
                                    colors: [Color.theme.primary, Color.theme.secondary],
                                    startPoint: .leading, endPoint: .trailing
                                )
                            )
                            .cornerRadius(14)
                        }
                        .disabled(authService.isLoading || email.isEmpty || password.isEmpty)

                        Button("Don't have an account? Sign up") {
                            showSignup = true
                        }
                        .font(.subheadline)
                        .foregroundColor(Color.theme.primary)
                    }
                    .padding()
                    .background(Color.theme.cardBackground)
                    .cornerRadius(16)
                    .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
                }
                .padding()
            }
            .background(
                LinearGradient(
                    colors: [Color.theme.backgroundTop, Color.theme.backgroundBottom],
                    startPoint: .top, endPoint: .bottom
                ).ignoresSafeArea()
            )
            .sheet(isPresented: $showSignup) {
                SignupView(authService: authService)
            }
        }
    }
}

struct SecureThemedField: View {
    let placeholder: String
    @Binding var text: String
    let icon: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(Color.theme.primary.opacity(0.6))
                .frame(width: 20)
            SecureField(placeholder, text: $text)
                .font(.subheadline)
        }
        .padding(12)
        .background(Color.theme.primary.opacity(0.04))
        .cornerRadius(10)
    }
}
