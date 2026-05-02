import Foundation

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published var stats: Stats?
    @Published var recentDistributions: [Distribution] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    func loadDashboard() async {
        isLoading = true
        errorMessage = nil

        do {
            let fetchedStats = try await APIService.shared.fetchStats()
            stats = fetchedStats
            recentDistributions = fetchedStats.recentDistributions ?? []
        } catch {
            errorMessage = error.localizedDescription
        }

        do {
            let distributions = try await APIService.shared.fetchDistributions()
            if recentDistributions.isEmpty {
                recentDistributions = Array(distributions.prefix(5))
            }
        } catch {
            // Stats already loaded; this is supplementary
        }

        isLoading = false
    }

    func refresh() async {
        await loadDashboard()
    }
}
