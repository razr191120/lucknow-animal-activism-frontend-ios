import SwiftUI
import MapKit

struct RoutePlannerView: View {
    @StateObject private var viewModel = RouteViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    addressInputSection
                    addressListSection
                    actionButtons
                    mapSection
                    routeInfoSection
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
            .navigationTitle("Route Planner")
            .onAppear {
                viewModel.locationService.requestPermission()
                viewModel.locationService.startUpdating()
            }
        }
    }

    // MARK: - Address Input

    private var addressInputSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Add Locations", systemImage: "mappin.and.ellipse")
                .font(.headline)
                .foregroundColor(Color.theme.textPrimary)

            HStack(spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(Color.theme.primary.opacity(0.5))
                    TextField("Enter address in Lucknow", text: $viewModel.addressInput)
                        .font(.subheadline)
                        .submitLabel(.done)
                        .onSubmit { viewModel.addAddress() }
                }
                .padding(12)
                .background(Color.theme.primary.opacity(0.04))
                .cornerRadius(10)

                Button {
                    viewModel.addAddress()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(Color.theme.primary)
                }
                .disabled(viewModel.addressInput.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .padding()
        .background(Color.theme.cardBackground)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }

    // MARK: - Address List

    private var addressListSection: some View {
        Group {
            if !viewModel.addresses.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("\(viewModel.addresses.count) locations")
                        .font(.caption.weight(.medium))
                        .foregroundColor(Color.theme.textSecondary)

                    ForEach(Array(viewModel.addresses.enumerated()), id: \.offset) { index, address in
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
                                .lineLimit(2)

                            Spacer()

                            Button {
                                withAnimation {
                                    viewModel.addresses.remove(at: index)
                                }
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(Color.theme.textSecondary.opacity(0.4))
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .padding()
                .background(Color.theme.cardBackground)
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
            }
        }
    }

    // MARK: - Action Buttons

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button {
                Task { await viewModel.geocodeAllAddresses() }
            } label: {
                HStack(spacing: 6) {
                    if viewModel.isGeocoding {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "location.magnifyingglass")
                    }
                    Text("Geocode")
                        .fontWeight(.medium)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .foregroundColor(.white)
                .background(Color.theme.primary)
                .cornerRadius(12)
            }
            .disabled(viewModel.addresses.isEmpty || viewModel.isGeocoding)

            Button {
                Task { await viewModel.optimizeRoute() }
            } label: {
                HStack(spacing: 6) {
                    if viewModel.isOptimizing {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "arrow.triangle.swap")
                    }
                    Text("Optimize")
                        .fontWeight(.medium)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .foregroundColor(.white)
                .background(Color.theme.secondary)
                .cornerRadius(12)
            }
            .disabled(viewModel.geocodedAddresses.count < 2 || viewModel.isOptimizing)
        }
    }

    // MARK: - Map

    private var mapSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Map", systemImage: "map.fill")
                .font(.headline)
                .foregroundColor(Color.theme.textPrimary)

            Map(coordinateRegion: $viewModel.mapRegion, annotationItems: mapAnnotations) { item in
                MapAnnotation(coordinate: item.coordinate) {
                    VStack(spacing: 2) {
                        ZStack {
                            Circle()
                                .fill(Color.theme.primary)
                                .frame(width: 30, height: 30)
                                .shadow(radius: 2)

                            Text("\(item.order)")
                                .font(.caption.bold())
                                .foregroundColor(.white)
                        }

                        Image(systemName: "triangle.fill")
                            .font(.system(size: 8))
                            .foregroundColor(Color.theme.primary)
                            .rotationEffect(.degrees(180))
                            .offset(y: -4)
                    }
                }
            }
            .frame(height: 300)
            .cornerRadius(14)
        }
        .padding()
        .background(Color.theme.cardBackground)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }

    // MARK: - Route Info

    @ViewBuilder
    private var routeInfoSection: some View {
        if let route = viewModel.optimizedRoute {
            VStack(alignment: .leading, spacing: 12) {
                Label("Optimized Route", systemImage: "checkmark.seal.fill")
                    .font(.headline)
                    .foregroundColor(Color.theme.success)

                if let distance = route.totalDistance {
                    HStack {
                        Image(systemName: "arrow.left.and.right")
                            .foregroundColor(Color.theme.primary)
                        Text(String(format: "Total Distance: %.1f km", distance))
                            .font(.subheadline)
                    }
                }

                if let time = route.estimatedTime {
                    HStack {
                        Image(systemName: "clock")
                            .foregroundColor(Color.theme.primary)
                        Text(String(format: "Estimated Time: %.0f min", time))
                            .font(.subheadline)
                    }
                }

                if let waypoints = route.waypoints {
                    ForEach(Array(waypoints.enumerated()), id: \.offset) { index, wp in
                        HStack(spacing: 8) {
                            Text("\(index + 1)")
                                .font(.caption2.weight(.bold))
                                .foregroundColor(.white)
                                .frame(width: 20, height: 20)
                                .background(Color.theme.secondary)
                                .clipShape(Circle())

                            Text(wp.address ?? String(format: "%.4f, %.4f", wp.lat, wp.lng))
                                .font(.caption)
                                .foregroundColor(Color.theme.textPrimary)
                        }
                    }
                }
            }
            .padding()
            .background(Color.theme.cardBackground)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
        }

        if let error = viewModel.errorMessage {
            ErrorBanner(message: error)
        }
    }

    // MARK: - Helpers

    private var mapAnnotations: [NumberedAnnotation] {
        viewModel.geocodedAddresses.enumerated().map { index, addr in
            NumberedAnnotation(
                id: addr.id,
                coordinate: addr.coordinate,
                order: index + 1
            )
        }
    }
}

struct NumberedAnnotation: Identifiable {
    let id: String
    let coordinate: CLLocationCoordinate2D
    let order: Int
}
