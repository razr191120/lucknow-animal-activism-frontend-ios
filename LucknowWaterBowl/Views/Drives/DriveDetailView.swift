import SwiftUI
import MapKit

struct DriveDetailView: View {
    let driveId: Int
    @StateObject private var viewModel = DrivesViewModel()

    var body: some View {
        ScrollView {
            if viewModel.isLoading {
                ProgressView()
                    .padding(.top, 60)
            } else if let drive = viewModel.selectedDrive {
                VStack(spacing: 20) {
                    driveHeader(drive)
                    addressesSection(drive)
                    distributionsSection
                    mapSection(drive)
                }
                .padding()
            }
        }
        .background(
            LinearGradient(
                colors: [Color.theme.backgroundTop, Color.theme.backgroundBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .navigationTitle(viewModel.selectedDrive?.name ?? "Drive")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadDriveDetail(id: driveId)
        }
    }

    private func driveHeader(_ drive: Drive) -> some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text(drive.name)
                        .font(.title2.bold())
                        .foregroundColor(Color.theme.textPrimary)

                    Text(drive.displayDate)
                        .font(.subheadline)
                        .foregroundColor(Color.theme.textSecondary)
                }
                Spacer()
                StatusBadge(status: drive.status ?? "planned")
            }

            if let desc = drive.description, !desc.isEmpty {
                Text(desc)
                    .font(.body)
                    .foregroundColor(Color.theme.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            HStack(spacing: 20) {
                StatPill(icon: "mappin", value: "\(drive.addresses?.count ?? 0)", label: "Locations")
                StatPill(icon: "drop.fill", value: "\(viewModel.driveDistributions.count)", label: "Bowls")
            }
        }
        .padding()
        .background(Color.theme.cardBackground)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }

    private func addressesSection(_ drive: Drive) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Addresses", systemImage: "mappin.and.ellipse")
                .font(.headline)
                .foregroundColor(Color.theme.textPrimary)

            if let addresses = drive.addresses, !addresses.isEmpty {
                ForEach(Array(addresses.enumerated()), id: \.offset) { index, address in
                    HStack(spacing: 10) {
                        Text("\(index + 1)")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.white)
                            .frame(width: 24, height: 24)
                            .background(Color.theme.primary)
                            .clipShape(Circle())

                        Text(address)
                            .font(.subheadline)
                            .foregroundColor(Color.theme.textPrimary)

                        Spacer()
                    }
                    .padding(.vertical, 4)
                }
            } else {
                Text("No addresses added")
                    .font(.subheadline)
                    .foregroundColor(Color.theme.textSecondary)
            }
        }
        .padding()
        .background(Color.theme.cardBackground)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }

    private var distributionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Distributions", systemImage: "drop.fill")
                .font(.headline)
                .foregroundColor(Color.theme.textPrimary)

            if viewModel.driveDistributions.isEmpty {
                Text("No distributions recorded yet")
                    .font(.subheadline)
                    .foregroundColor(Color.theme.textSecondary)
                    .padding(.vertical, 8)
            } else {
                ForEach(viewModel.driveDistributions) { dist in
                    RecentDistributionRow(distribution: dist)
                }
            }
        }
        .padding()
        .background(Color.theme.cardBackground)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }

    private func mapSection(_ drive: Drive) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Map", systemImage: "map")
                .font(.headline)
                .foregroundColor(Color.theme.textPrimary)

            DriveMapView(distributions: viewModel.driveDistributions)
                .frame(height: 250)
                .cornerRadius(12)
        }
        .padding()
        .background(Color.theme.cardBackground)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
}

struct StatPill: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(Color.theme.primary)
            Text(value)
                .font(.subheadline.bold())
                .foregroundColor(Color.theme.textPrimary)
            Text(label)
                .font(.caption)
                .foregroundColor(Color.theme.textSecondary)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(Color.theme.primary.opacity(0.08))
        .cornerRadius(20)
    }
}

struct DriveMapView: View {
    let distributions: [Distribution]

    var body: some View {
        Map(coordinateRegion: .constant(region), annotationItems: annotations) { item in
            MapAnnotation(coordinate: item.coordinate) {
                Image(systemName: "drop.fill")
                    .foregroundColor(Color.theme.primary)
                    .font(.title3)
                    .background(
                        Circle()
                            .fill(Color.white)
                            .frame(width: 28, height: 28)
                            .shadow(radius: 2)
                    )
            }
        }
    }

    private var annotations: [MapPoint] {
        distributions.compactMap { dist in
            guard let lat = dist.latitude, let lng = dist.longitude else { return nil }
            return MapPoint(
                id: dist.id,
                coordinate: CLLocationCoordinate2D(latitude: lat, longitude: lng)
            )
        }
    }

    private var region: MKCoordinateRegion {
        guard !annotations.isEmpty else {
            return MKCoordinateRegion(
                center: LocationService.lucknowCenter,
                span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
            )
        }
        let lats = annotations.map(\.coordinate.latitude)
        let lngs = annotations.map(\.coordinate.longitude)
        let center = CLLocationCoordinate2D(
            latitude: (lats.min()! + lats.max()!) / 2,
            longitude: (lngs.min()! + lngs.max()!) / 2
        )
        let span = MKCoordinateSpan(
            latitudeDelta: max((lats.max()! - lats.min()!) * 1.5, 0.02),
            longitudeDelta: max((lngs.max()! - lngs.min()!) * 1.5, 0.02)
        )
        return MKCoordinateRegion(center: center, span: span)
    }
}

struct MapPoint: Identifiable {
    let id: Int
    let coordinate: CLLocationCoordinate2D
}
