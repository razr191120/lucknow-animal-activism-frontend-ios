import SwiftUI
import MapKit

struct DistributionDetailView: View {
    let distribution: Distribution

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                photosSection
                detailsSection
                locationSection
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
        .navigationTitle("Distribution")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var photosSection: some View {
        VStack(spacing: 12) {
            if let url = distribution.fullPhotoURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(height: 220)
                            .clipped()
                            .cornerRadius(14)
                    case .failure:
                        photoPlaceholder(icon: "photo", text: "Could not load photo")
                    case .empty:
                        ProgressView()
                            .frame(height: 220)
                    @unknown default:
                        EmptyView()
                    }
                }
            }

            if let url = distribution.fullOwnerPhotoURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(height: 160)
                            .clipped()
                            .cornerRadius(14)
                    case .failure:
                        photoPlaceholder(icon: "person.crop.rectangle", text: "Could not load photo")
                    case .empty:
                        ProgressView()
                            .frame(height: 160)
                    @unknown default:
                        EmptyView()
                    }
                }
            }
        }
    }

    private func photoPlaceholder(icon: String, text: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.largeTitle)
                .foregroundColor(Color.theme.textSecondary.opacity(0.4))
            Text(text)
                .font(.caption)
                .foregroundColor(Color.theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 120)
        .background(Color.theme.primary.opacity(0.04))
        .cornerRadius(14)
    }

    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Details", systemImage: "info.circle")
                .font(.headline)
                .foregroundColor(Color.theme.textPrimary)

            DetailRow(label: "Name", value: distribution.name ?? "—")
            DetailRow(label: "Contact", value: distribution.contact ?? "—")
            DetailRow(label: "Description", value: distribution.description ?? "—")
            DetailRow(label: "Recorded", value: distribution.displayDate)
        }
        .padding()
        .background(Color.theme.cardBackground)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }

    private var locationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Location", systemImage: "mappin.and.ellipse")
                .font(.headline)
                .foregroundColor(Color.theme.textPrimary)

            if let address = distribution.address, !address.isEmpty {
                Text(address)
                    .font(.subheadline)
                    .foregroundColor(Color.theme.textSecondary)
            }

            if let lat = distribution.latitude, let lng = distribution.longitude {
                let coord = CLLocationCoordinate2D(latitude: lat, longitude: lng)
                Map(coordinateRegion: .constant(
                    MKCoordinateRegion(
                        center: coord,
                        span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
                    )
                ), annotationItems: [MapPoint(id: distribution.id, coordinate: coord)]) { item in
                    MapAnnotation(coordinate: item.coordinate) {
                        Image(systemName: "drop.fill")
                            .foregroundColor(Color.theme.primary)
                            .font(.title2)
                            .background(
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 30, height: 30)
                                    .shadow(radius: 3)
                            )
                    }
                }
                .frame(height: 200)
                .cornerRadius(12)
            }
        }
        .padding()
        .background(Color.theme.cardBackground)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
}

struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.caption)
                .foregroundColor(Color.theme.textSecondary)
                .frame(width: 80, alignment: .leading)

            Text(value)
                .font(.subheadline)
                .foregroundColor(Color.theme.textPrimary)

            Spacer()
        }
    }
}
