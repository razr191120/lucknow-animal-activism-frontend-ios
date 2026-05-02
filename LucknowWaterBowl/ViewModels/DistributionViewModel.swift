import Foundation
import UIKit
import CoreLocation

@MainActor
final class DistributionViewModel: ObservableObject {
    @Published var name = ""
    @Published var contact = ""
    @Published var descriptionText = ""
    @Published var address = ""
    @Published var selectedDriveId: Int?
    @Published var waterBowlPhoto: UIImage?
    @Published var ownerPhoto: UIImage?
    @Published var isSubmitting = false
    @Published var errorMessage: String?
    @Published var successMessage: String?
    @Published var distributions: [Distribution] = []
    @Published var availableDrives: [Drive] = []

    let locationService = LocationService()

    func setup() {
        locationService.requestPermission()
        locationService.startUpdating()
    }

    func loadDrives() async {
        do {
            availableDrives = try await APIService.shared.fetchDrives()
        } catch {
            // Non-critical
        }
    }

    func loadDistributions() async {
        do {
            distributions = try await APIService.shared.fetchDistributions()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateAddress() async {
        guard let coordinate = locationService.currentLocation else { return }
        _ = await locationService.reverseGeocode(coordinate)
        address = locationService.currentAddress
    }

    func submit() async {
        guard validate() else { return }

        isSubmitting = true
        errorMessage = nil
        successMessage = nil

        let coordinate = locationService.currentLocation ?? LocationService.lucknowCenter

        do {
            _ = try await APIService.shared.recordDistribution(
                name: name,
                contact: contact,
                description: descriptionText,
                latitude: coordinate.latitude,
                longitude: coordinate.longitude,
                address: address,
                driveId: selectedDriveId,
                waterBowlPhoto: waterBowlPhoto,
                ownerPhoto: ownerPhoto
            )
            successMessage = "Distribution recorded successfully!"
            resetForm()
        } catch {
            errorMessage = error.localizedDescription
        }

        isSubmitting = false
    }

    private func validate() -> Bool {
        if name.trimmingCharacters(in: .whitespaces).isEmpty {
            errorMessage = "Please enter a name"
            return false
        }
        if waterBowlPhoto == nil {
            errorMessage = "Please take a photo of the water bowl"
            return false
        }
        return true
    }

    private func resetForm() {
        name = ""
        contact = ""
        descriptionText = ""
        waterBowlPhoto = nil
        ownerPhoto = nil
        selectedDriveId = nil
    }
}
