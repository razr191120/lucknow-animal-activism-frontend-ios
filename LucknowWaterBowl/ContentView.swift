import SwiftUI

struct ContentView: View {
    @ObservedObject var authService: AuthService
    @State private var selectedTab: Tab = .dashboard

    enum Tab: String, CaseIterable {
        case dashboard, drives, record, route, gallery, admin
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardView()
                .tabItem {
                    Label("Dashboard", systemImage: "drop.fill")
                }
                .tag(Tab.dashboard)

            DrivesListView()
                .tabItem {
                    Label("Drives", systemImage: "car.fill")
                }
                .tag(Tab.drives)

            RecordDistributionView()
                .tabItem {
                    Label("Record", systemImage: "camera.fill")
                }
                .tag(Tab.record)

            RoutePlannerView()
                .tabItem {
                    Label("Route", systemImage: "map.fill")
                }
                .tag(Tab.route)

            GalleryView()
                .tabItem {
                    Label("Gallery", systemImage: "photo.on.rectangle.angled")
                }
                .tag(Tab.gallery)

            if authService.isAdmin {
                AdminView()
                    .tabItem {
                        Label("Admin", systemImage: "gearshape.fill")
                    }
                    .tag(Tab.admin)
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Text(authService.currentUser?.fullName ?? "")
                    Text(authService.currentUser?.email ?? "")
                    Divider()
                    Button("Logout", role: .destructive) {
                        authService.logout()
                    }
                } label: {
                    Image(systemName: "person.circle")
                }
            }
        }
    }
}
