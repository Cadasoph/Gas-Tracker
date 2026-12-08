import SwiftUI

/// App shell. Each tab maps to a group of SRS use cases. Replace a placeholder
/// with your real screen when your use case is ready.
struct RootTabView: View {
    var body: some View {
        TabView {
            PlaceholderView(title: "Stations",
                            detail: "UC 4 Search for gas stations, UC 5 Search by location and radius, UC 6 Station details")
                .tabItem { Label("Stations", systemImage: "fuelpump") }

            PlaceholderView(title: "Compare",
                            detail: "UC 7 Compare prices, UC 8 Price history, UC 9 Calculator")
                .tabItem { Label("Compare", systemImage: "chart.bar") }

            PlaceholderView(title: "Track",
                            detail: "UC 11 Record a fill up, UC 12 Pump counter, UC 13 Spending, UC 14 Savings, UC 15 Budget")
                .tabItem { Label("Track", systemImage: "dollarsign.circle") }

            VehicleListView()                                   // UC 3
                .tabItem { Label("Vehicles", systemImage: "car") }

            PlaceholderView(title: "Account",
                            detail: "UC 1 Create account, UC 2 Sign in and profile, UC 17 Price alerts")
                .tabItem { Label("Account", systemImage: "person.crop.circle") }
        }
    }
}
