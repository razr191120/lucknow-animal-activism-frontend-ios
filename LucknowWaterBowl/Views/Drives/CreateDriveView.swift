import SwiftUI

struct CreateDriveView: View {
    @ObservedObject var viewModel: DrivesViewModel
    @Binding var isPresented: Bool

    @State private var name = ""
    @State private var date = Date()
    @State private var description = ""
    @State private var addressInput = ""
    @State private var addresses: [String] = []

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Drive Name", text: $name)
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    TextField("Description (optional)", text: $description, axis: .vertical)
                        .lineLimit(3...6)
                } header: {
                    Label("Drive Details", systemImage: "car.fill")
                }

                Section {
                    HStack {
                        TextField("Add address", text: $addressInput)
                        Button {
                            addAddress()
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .foregroundColor(Color.theme.primary)
                        }
                        .disabled(addressInput.trimmingCharacters(in: .whitespaces).isEmpty)
                    }

                    ForEach(Array(addresses.enumerated()), id: \.offset) { index, address in
                        HStack {
                            Text("\(index + 1).")
                                .font(.caption.weight(.bold))
                                .foregroundColor(Color.theme.primary)
                            Text(address)
                                .font(.subheadline)
                        }
                    }
                    .onDelete { offsets in
                        addresses.remove(atOffsets: offsets)
                    }
                } header: {
                    Label("Distribution Addresses", systemImage: "mappin")
                } footer: {
                    Text("Add locations where water bowls will be placed")
                }

                if let error = viewModel.errorMessage {
                    Section {
                        ErrorBanner(message: error)
                    }
                }

                if let success = viewModel.successMessage {
                    Section {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(Color.theme.success)
                            Text(success)
                                .foregroundColor(Color.theme.success)
                        }
                    }
                }
            }
            .navigationTitle("New Drive")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        isPresented = false
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        Task {
                            await viewModel.createDrive(
                                name: name,
                                date: date,
                                description: description,
                                addresses: addresses
                            )
                            if viewModel.errorMessage == nil {
                                try? await Task.sleep(nanoseconds: 1_000_000_000)
                                isPresented = false
                            }
                        }
                    } label: {
                        if viewModel.isCreating {
                            ProgressView()
                        } else {
                            Text("Create")
                                .fontWeight(.semibold)
                        }
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty || viewModel.isCreating)
                }
            }
        }
    }

    private func addAddress() {
        let trimmed = addressInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        addresses.append(trimmed)
        addressInput = ""
    }
}
