import Foundation

@MainActor
final class DrivesViewModel: ObservableObject {
    @Published var drives: [Drive] = []
    @Published var selectedDrive: Drive?
    @Published var driveDistributions: [Distribution] = []
    @Published var isLoading = false
    @Published var isCreating = false
    @Published var errorMessage: String?
    @Published var successMessage: String?

    func loadDrives() async {
        isLoading = true
        errorMessage = nil
        do {
            drives = try await APIService.shared.fetchDrives()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func loadDriveDetail(id: Int) async {
        isLoading = true
        errorMessage = nil
        do {
            selectedDrive = try await APIService.shared.fetchDrive(id: id)
        } catch {
            errorMessage = error.localizedDescription
        }

        do {
            let allDistributions = try await APIService.shared.fetchDistributions()
            driveDistributions = allDistributions.filter { $0.driveId == id }
        } catch {
            // Non-critical
        }
        isLoading = false
    }

    func createDrive(
        name: String,
        date: Date,
        description: String,
        addresses: [String]
    ) async {
        isCreating = true
        errorMessage = nil
        successMessage = nil

        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        let request = CreateDriveRequest(
            name: name,
            date: formatter.string(from: date),
            description: description.isEmpty ? nil : description,
            addresses: addresses.isEmpty ? nil : addresses
        )

        do {
            let newDrive = try await APIService.shared.createDrive(request)
            drives.insert(newDrive, at: 0)
            successMessage = "Drive '\(name)' created successfully!"
        } catch {
            errorMessage = error.localizedDescription
        }
        isCreating = false
    }
}
