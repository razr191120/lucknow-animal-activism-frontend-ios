import SwiftUI

struct DrivesListView: View {
    @StateObject private var viewModel = DrivesViewModel()
    @State private var showCreateSheet = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color.theme.backgroundTop, Color.theme.backgroundBottom],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                if viewModel.isLoading && viewModel.drives.isEmpty {
                    ProgressView("Loading drives...")
                        .tint(Color.theme.primary)
                } else if viewModel.drives.isEmpty {
                    emptyState
                } else {
                    drivesList
                }
            }
            .navigationTitle("Drives")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showCreateSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                            .foregroundColor(Color.theme.primary)
                    }
                }
            }
            .sheet(isPresented: $showCreateSheet) {
                CreateDriveView(viewModel: viewModel, isPresented: $showCreateSheet)
            }
            .refreshable {
                await viewModel.loadDrives()
            }
            .task {
                await viewModel.loadDrives()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "car.fill")
                .font(.system(size: 48))
                .foregroundColor(Color.theme.primary.opacity(0.4))

            Text("No drives yet")
                .font(.title3.weight(.medium))
                .foregroundColor(Color.theme.textPrimary)

            Text("Create your first water bowl distribution drive")
                .font(.subheadline)
                .foregroundColor(Color.theme.textSecondary)
                .multilineTextAlignment(.center)

            Button {
                showCreateSheet = true
            } label: {
                Label("Create Drive", systemImage: "plus")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.theme.primary)
                    .cornerRadius(12)
            }
        }
        .padding(40)
    }

    private var drivesList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(viewModel.drives) { drive in
                    NavigationLink(destination: DriveDetailView(driveId: drive.id)) {
                        DriveCard(drive: drive)
                    }
                }
            }
            .padding()
        }
    }
}

struct DriveCard: View {
    let drive: Drive

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(drive.name)
                        .font(.headline)
                        .foregroundColor(Color.theme.textPrimary)

                    Text(drive.displayDate)
                        .font(.caption)
                        .foregroundColor(Color.theme.textSecondary)
                }

                Spacer()

                StatusBadge(status: drive.status ?? "planned")
            }

            if let desc = drive.description, !desc.isEmpty {
                Text(desc)
                    .font(.subheadline)
                    .foregroundColor(Color.theme.textSecondary)
                    .lineLimit(2)
            }

            HStack(spacing: 16) {
                Label(
                    "\(drive.addresses?.count ?? 0) locations",
                    systemImage: "mappin"
                )
                .font(.caption)
                .foregroundColor(Color.theme.primary)

                if let count = drive.distributionCount {
                    Label(
                        "\(count) bowls",
                        systemImage: "drop.fill"
                    )
                    .font(.caption)
                    .foregroundColor(Color.theme.secondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(Color.theme.textSecondary.opacity(0.5))
            }
        }
        .padding()
        .background(Color.theme.cardBackground)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
    }
}

struct StatusBadge: View {
    let status: String

    var body: some View {
        Text(status.capitalized)
            .font(.caption2.weight(.semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(color)
            .cornerRadius(8)
    }

    private var color: Color {
        switch status.lowercased() {
        case "active": return Color.theme.success
        case "completed": return Color.theme.primary
        case "planned": return Color.theme.warning
        default: return Color.gray
        }
    }
}
