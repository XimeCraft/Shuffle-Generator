import SwiftUI

struct ContentView: View {
    @StateObject private var store = DataStore.shared

    var body: some View {
        TabView {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }

            StatisticsView()
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
        }
        .tint(WarmPalette.accent)
        .environmentObject(store)
    }
}

#Preview {
    ContentView()
}
