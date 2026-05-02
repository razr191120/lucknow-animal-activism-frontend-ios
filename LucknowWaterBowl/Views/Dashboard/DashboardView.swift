import SwiftUI

struct DashboardView: View {
    @StateObject private var viewModel = DashboardViewModel()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerSection
                    statsGrid
                    recentSection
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
            .navigationTitle("Dashboard")
            .refreshable {
                await viewModel.refresh()
            }
            .task {
                await viewModel.loadDashboard()
            }
            .overlay {
                if viewModel.isLoading && viewModel.stats == nil {
                    ProgressView("Loading dashboard...")
                        .tint(Color.theme.primary)
                }
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 8) {
            Image(systemName: "drop.fill")
                .font(.system(size: 44))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.theme.primary, Color.theme.accent],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text(AppConfig.appName)
                .font(.title2.bold())
                .foregroundColor(Color.theme.textPrimary)

            Text(AppConfig.appTagline)
                .font(.subheadline)
                .foregroundColor(Color.theme.textSecondary)
        }
        .padding(.top, 8)
    }

    // MARK: - Stats Grid

    private var statsGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 14) {
            StatsCard(
                title: "Total Drives",
                value: "\(viewModel.stats?.totalDrives ?? 0)",
                icon: "car.fill",
                color: Color.theme.primary
            )
            StatsCard(
                title: "Distributions",
                value: "\(viewModel.stats?.totalDistributions ?? 0)",
                icon: "drop.fill",
                color: Color.theme.secondary
            )
            StatsCard(
                title: "Locations",
                value: "\(viewModel.stats?.totalAddresses ?? 0)",
                icon: "mappin.and.ellipse",
                color: Color.theme.warning
            )
            StatsCard(
                title: "Bowls Placed",
                value: "\(viewModel.stats?.totalDistributions ?? 0)",
                icon: "checkmark.seal.fill",
                color: Color.theme.success
            )
        }
    }

    // MARK: - Recent Distributions

    private var recentSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "clock.arrow.circlepath")
                    .foregroundColor(Color.theme.primary)
                Text("Recent Activity")
                    .font(.headline)
                    .foregroundColor(Color.theme.textPrimary)
                Spacer()
            }

            if viewModel.recentDistributions.isEmpty && !viewModel.isLoading {
                emptyState
            } else {
                ForEach(viewModel.recentDistributions) { distribution in
                    RecentDistributionRow(distribution: distribution)
                }
            }

            if let error = viewModel.errorMessage {
                ErrorBanner(message: error)
            }
        }
        .padding()
        .background(Color.theme.cardBackground)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "tray")
                .font(.system(size: 36))
                .foregroundColor(Color.theme.textSecondary.opacity(0.5))
            Text("No distributions yet")
                .font(.subheadline)
                .foregroundColor(Color.theme.textSecondary)
            Text("Start recording water bowl distributions!")
                .font(.caption)
                .foregroundColor(Color.theme.textSecondary.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
    }
}

struct RecentDistributionRow: View {
    let distribution: Distribution

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.theme.primary, Color.theme.accent],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 40, height: 40)
                .overlay {
                    Image(systemName: "drop.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(distribution.name ?? "Unknown")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(Color.theme.textPrimary)

                if let address = distribution.address, !address.isEmpty {
                    Text(address)
                        .font(.caption)
                        .foregroundColor(Color.theme.textSecondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            Text(distribution.displayDate)
                .font(.caption2)
                .foregroundColor(Color.theme.textSecondary)
        }
        .padding(.vertical, 4)
    }
}

struct ErrorBanner: View {
    let message: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(Color.theme.warning)
            Text(message)
                .font(.caption)
                .foregroundColor(Color.theme.textSecondary)
        }
        .padding(12)
        .background(Color.theme.warning.opacity(0.1))
        .cornerRadius(8)
    }
}
