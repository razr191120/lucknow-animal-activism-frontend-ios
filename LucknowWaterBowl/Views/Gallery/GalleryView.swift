import SwiftUI

struct GalleryView: View {
    @State private var distributions: [Distribution] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var selectedDistribution: Distribution?

    private let columns = [
        GridItem(.flexible(), spacing: 4),
        GridItem(.flexible(), spacing: 4),
        GridItem(.flexible(), spacing: 4)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color.theme.backgroundTop, Color.theme.backgroundBottom],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                if isLoading && distributions.isEmpty {
                    ProgressView("Loading gallery...")
                        .tint(Color.theme.primary)
                } else if photoDistributions.isEmpty {
                    emptyGallery
                } else {
                    galleryGrid
                }
            }
            .navigationTitle("Gallery")
            .refreshable { await loadDistributions() }
            .task { await loadDistributions() }
            .sheet(item: $selectedDistribution) { dist in
                NavigationStack {
                    DistributionDetailView(distribution: dist)
                        .toolbar {
                            ToolbarItem(placement: .navigationBarTrailing) {
                                Button("Done") { selectedDistribution = nil }
                            }
                        }
                }
            }
        }
    }

    private var photoDistributions: [Distribution] {
        distributions.filter { $0.fullPhotoURL != nil }
    }

    private var emptyGallery: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 48))
                .foregroundColor(Color.theme.primary.opacity(0.4))

            Text("No photos yet")
                .font(.title3.weight(.medium))
                .foregroundColor(Color.theme.textPrimary)

            Text("Photos will appear here as distributions are recorded")
                .font(.subheadline)
                .foregroundColor(Color.theme.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }

    private var galleryGrid: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 4) {
                ForEach(photoDistributions) { distribution in
                    GalleryThumbnail(distribution: distribution)
                        .onTapGesture {
                            selectedDistribution = distribution
                        }
                }
            }
            .padding(4)
        }
    }

    private func loadDistributions() async {
        isLoading = true
        do {
            distributions = try await APIService.shared.fetchDistributions()
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}

struct GalleryThumbnail: View {
    let distribution: Distribution

    var body: some View {
        GeometryReader { geometry in
            if let url = distribution.fullPhotoURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(
                                width: geometry.size.width,
                                height: geometry.size.width
                            )
                            .clipped()
                    case .failure:
                        placeholder
                    case .empty:
                        ProgressView()
                            .frame(
                                width: geometry.size.width,
                                height: geometry.size.width
                            )
                    @unknown default:
                        placeholder
                    }
                }
            } else {
                placeholder
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .cornerRadius(4)
    }

    private var placeholder: some View {
        ZStack {
            Color.theme.primary.opacity(0.08)
            Image(systemName: "drop.fill")
                .foregroundColor(Color.theme.primary.opacity(0.3))
        }
    }
}
