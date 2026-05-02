import SwiftUI

struct ContentView: View {
    @State private var selectedTab: Tab = .dashboard

    enum Tab: String, CaseIterable {
        case dashboard, drives, record, route, gallery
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
        }
    }
}
