import SwiftUI

struct SignupView: View {
    @ObservedObject var authService: AuthService
    @Environment(\.dismiss) private var dismiss
    @State private var fullName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Image(systemName: "drop.fill")
                        .font(.system(size: 48))
                        .foregroundColor(Color.theme.primary)

                    Text("Join the Drive")
                        .font(.title2.bold())
                        .foregroundColor(Color.theme.textPrimary)

                    Text("Create your account to start helping animals")
                        .font(.subheadline)
                        .foregroundColor(Color.theme.textSecondary)

                    VStack(spacing: 14) {
                        if let error = errorMessage {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(Color.theme.destructive)
                                .padding(10)
                                .background(Color.theme.destructive.opacity(0.1))
                                .cornerRadius(8)
                        }

                        ThemedTextField(placeholder: "Full Name", text: $fullName, icon: "person")
                        ThemedTextField(placeholder: "Email", text: $email, icon: "envelope")
                        SecureThemedField(placeholder: "Password (6+ chars)", text: $password, icon: "lock")
                        SecureThemedField(placeholder: "Confirm Password", text: $confirmPassword, icon: "lock")

                        Button {
                            errorMessage = nil
                            guard password == confirmPassword else {
                                errorMessage = "Passwords do not match"
                                return
                            }
                            guard password.count >= 6 else {
                                errorMessage = "Password must be at least 6 characters"
                                return
                            }
                            Task {
                                do {
                                    try await authService.signup(email: email, fullName: fullName, password: password)
                                    dismiss()
                                } catch {
                                    errorMessage = error.localizedDescription
                                }
                            }
                        } label: {
                            HStack {
                                if authService.isLoading {
                                    ProgressView().tint(.white)
                                } else {
                                    Text("Create Account").fontWeight(.semibold)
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
                        .disabled(authService.isLoading || fullName.isEmpty || email.isEmpty || password.isEmpty)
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
            .navigationTitle("Sign Up")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
