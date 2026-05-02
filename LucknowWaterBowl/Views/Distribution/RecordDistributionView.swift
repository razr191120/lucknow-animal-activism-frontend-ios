import SwiftUI
import PhotosUI

struct RecordDistributionView: View {
    @StateObject private var viewModel = DistributionViewModel()
    @State private var showWaterBowlCamera = false
    @State private var showOwnerCamera = false
    @State private var showWaterBowlPicker = false
    @State private var showOwnerPicker = false
    @State private var showPhotoSourceSheet: PhotoTarget?

    enum PhotoTarget: Identifiable {
        case waterBowl, owner
        var id: Self { self }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    photosSection
                    formSection
                    locationSection
                    submitButton
                    messagesSection
                }
                .padding()
            }
            .background(
                LinearGradient(
                    colors: [Color.theme.backgroundTop, Color.theme.backgroundBottom],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Record Distribution")
            .sheet(isPresented: $showWaterBowlCamera) {
                CameraView(image: $viewModel.waterBowlPhoto)
            }
            .sheet(isPresented: $showOwnerCamera) {
                CameraView(image: $viewModel.ownerPhoto)
            }
            .sheet(isPresented: $showWaterBowlPicker) {
                PhotoLibraryPicker(image: $viewModel.waterBowlPhoto)
            }
            .sheet(isPresented: $showOwnerPicker) {
                PhotoLibraryPicker(image: $viewModel.ownerPhoto)
            }
            .confirmationDialog(
                "Choose Photo Source",
                isPresented: .init(
                    get: { showPhotoSourceSheet != nil },
                    set: { if !$0 { showPhotoSourceSheet = nil } }
                ),
                presenting: showPhotoSourceSheet
            ) { target in
                if ImageSourceType.isCameraAvailable {
                    Button("Camera") {
                        switch target {
                        case .waterBowl: showWaterBowlCamera = true
                        case .owner: showOwnerCamera = true
                        }
                    }
                }
                Button("Photo Library") {
                    switch target {
                    case .waterBowl: showWaterBowlPicker = true
                    case .owner: showOwnerPicker = true
                    }
                }
                Button("Cancel", role: .cancel) {}
            }
            .onAppear {
                viewModel.setup()
            }
            .task {
                await viewModel.loadDrives()
                await viewModel.updateAddress()
            }
        }
    }

    // MARK: - Photos Section

    private var photosSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Photos", systemImage: "camera.fill")
                .font(.headline)
                .foregroundColor(Color.theme.textPrimary)

            HStack(spacing: 14) {
                PhotoCaptureCard(
                    title: "Water Bowl",
                    image: viewModel.waterBowlPhoto,
                    icon: "drop.fill",
                    isRequired: true
                ) {
                    showPhotoSourceSheet = .waterBowl
                }

                PhotoCaptureCard(
                    title: "Volunteer",
                    image: viewModel.ownerPhoto,
                    icon: "person.fill",
                    isRequired: false
                ) {
                    showPhotoSourceSheet = .owner
                }
            }
        }
        .padding()
        .background(Color.theme.cardBackground)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }

    // MARK: - Form Section

    private var formSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label("Details", systemImage: "pencil.line")
                .font(.headline)
                .foregroundColor(Color.theme.textPrimary)

            ThemedTextField(placeholder: "Your Name *", text: $viewModel.name, icon: "person")
            ThemedTextField(placeholder: "Contact Number", text: $viewModel.contact, icon: "phone")
            ThemedTextField(
                placeholder: "Description (animal type, area, etc.)",
                text: $viewModel.descriptionText,
                icon: "text.alignleft"
            )

            if !viewModel.availableDrives.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Link to Drive (optional)")
                        .font(.caption)
                        .foregroundColor(Color.theme.textSecondary)

                    Picker("Drive", selection: $viewModel.selectedDriveId) {
                        Text("None").tag(nil as Int?)
                        ForEach(viewModel.availableDrives) { drive in
                            Text(drive.name).tag(drive.id as Int?)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(Color.theme.primary)
                }
            }
        }
        .padding()
        .background(Color.theme.cardBackground)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }

    // MARK: - Location Section

    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Location", systemImage: "location.fill")
                .font(.headline)
                .foregroundColor(Color.theme.textPrimary)

            ThemedTextField(placeholder: "Address", text: $viewModel.address, icon: "mappin")

            if let coord = viewModel.locationService.currentLocation {
                HStack(spacing: 4) {
                    Image(systemName: "location.fill")
                        .font(.caption2)
                        .foregroundColor(Color.theme.success)
                    Text(String(format: "%.4f, %.4f", coord.latitude, coord.longitude))
                        .font(.caption)
                        .foregroundColor(Color.theme.textSecondary)
                }
            } else {
                HStack(spacing: 4) {
                    Image(systemName: "location.slash")
                        .font(.caption2)
                        .foregroundColor(Color.theme.warning)
                    Text("Acquiring location...")
                        .font(.caption)
                        .foregroundColor(Color.theme.textSecondary)
                }
            }

            Button {
                Task { await viewModel.updateAddress() }
            } label: {
                Label("Refresh Location", systemImage: "arrow.clockwise")
                    .font(.caption)
                    .foregroundColor(Color.theme.primary)
            }
        }
        .padding()
        .background(Color.theme.cardBackground)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }

    // MARK: - Submit

    private var submitButton: some View {
        Button {
            Task { await viewModel.submit() }
        } label: {
            HStack(spacing: 8) {
                if viewModel.isSubmitting {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "paperplane.fill")
                }
                Text(viewModel.isSubmitting ? "Submitting..." : "Record Distribution")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .foregroundColor(.white)
            .background(
                LinearGradient(
                    colors: [Color.theme.primary, Color.theme.secondary],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(14)
            .shadow(color: Color.theme.primary.opacity(0.3), radius: 8, y: 4)
        }
        .disabled(viewModel.isSubmitting)
    }

    // MARK: - Messages

    private var messagesSection: some View {
        VStack(spacing: 8) {
            if let error = viewModel.errorMessage {
                ErrorBanner(message: error)
            }
            if let success = viewModel.successMessage {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(Color.theme.success)
                    Text(success)
                        .font(.subheadline)
                        .foregroundColor(Color.theme.success)
                }
                .padding()
                .background(Color.theme.success.opacity(0.1))
                .cornerRadius(10)
            }
        }
    }
}

// MARK: - Supporting Views

struct PhotoCaptureCard: View {
    let title: String
    let image: UIImage?
    let icon: String
    let isRequired: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 120)
                        .clipped()
                        .cornerRadius(10)
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: icon)
                            .font(.system(size: 28))
                            .foregroundColor(Color.theme.primary.opacity(0.6))
                        Text("Tap to capture")
                            .font(.caption)
                            .foregroundColor(Color.theme.textSecondary)
                    }
                    .frame(height: 120)
                    .frame(maxWidth: .infinity)
                    .background(Color.theme.primary.opacity(0.06))
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .strokeBorder(
                                Color.theme.primary.opacity(0.2),
                                style: StrokeStyle(lineWidth: 1.5, dash: [6])
                            )
                    )
                }

                HStack(spacing: 4) {
                    Text(title)
                        .font(.caption.weight(.medium))
                        .foregroundColor(Color.theme.textPrimary)
                    if isRequired {
                        Text("*")
                            .font(.caption)
                            .foregroundColor(Color.theme.destructive)
                    }
                }
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

struct ThemedTextField: View {
    let placeholder: String
    @Binding var text: String
    let icon: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(Color.theme.primary.opacity(0.6))
                .frame(width: 20)

            TextField(placeholder, text: $text)
                .font(.subheadline)
        }
        .padding(12)
        .background(Color.theme.primary.opacity(0.04))
        .cornerRadius(10)
    }
}

struct PhotoLibraryPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.sourceType = .photoLibrary
        picker.allowsEditing = true
        return picker
    }

    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: PhotoLibraryPicker

        init(_ parent: PhotoLibraryPicker) {
            self.parent = parent
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]
        ) {
            if let edited = info[.editedImage] as? UIImage {
                parent.image = edited
            } else if let original = info[.originalImage] as? UIImage {
                parent.image = original
            }
            parent.dismiss()
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.dismiss()
        }
    }
}
