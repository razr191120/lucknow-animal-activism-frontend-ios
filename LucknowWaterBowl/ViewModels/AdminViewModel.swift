import Foundation

@MainActor
final class AdminViewModel: ObservableObject {
    @Published var users: [UserModel] = []
    @Published var drives: [Drive] = []
    @Published var distributions: [Distribution] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    func loadAll() async {
        isLoading = true
        async let u = loadUsers()
        async let d = loadDrives()
        async let dist = loadDistributions()
        _ = await (u, d, dist)
        isLoading = false
    }

    private func loadUsers() async {
        do { users = try await APIService.shared.adminGetUsers() }
        catch { errorMessage = error.localizedDescription }
    }

    private func loadDrives() async {
        do { drives = try await APIService.shared.fetchDrives() }
        catch { /* non-critical */ }
    }

    private func loadDistributions() async {
        do { distributions = try await APIService.shared.fetchDistributions() }
        catch { /* non-critical */ }
    }

    func createUser(fullName: String, email: String, password: String) async {
        do {
            _ = try await APIService.shared.adminCreateUser(email: email, fullName: fullName, password: password)
            successMessage = "User created"
            await loadUsers()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleRole(_ user: UserModel) async {
        let newRole = user.isAdmin ? "member" : "admin"
        do {
            _ = try await APIService.shared.adminUpdateUser(userId: user.id, updates: UserUpdateRequest(role: newRole))
            await loadUsers()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleActive(_ user: UserModel) async {
        do {
            _ = try await APIService.shared.adminUpdateUser(userId: user.id, updates: UserUpdateRequest(isActive: !user.isActive))
            await loadUsers()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteUser(_ userId: String) async {
        do {
            try await APIService.shared.adminDeleteUser(userId: userId)
            successMessage = "User deleted"
            await loadUsers()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteDrive(_ driveId: Int) async {
        do {
            try await APIService.shared.adminDeleteDrive(driveId: String(driveId))
            successMessage = "Drive deleted"
            await loadDrives()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteDistribution(_ distId: Int) async {
        do {
            try await APIService.shared.adminDeleteDistribution(distId: String(distId))
            successMessage = "Distribution deleted"
            await loadDistributions()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
