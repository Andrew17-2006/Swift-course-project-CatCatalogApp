import SwiftUI

struct ContentView: View {
    @StateObject private var favoritesVM = FavoritesViewModel()

    var body: some View {
        TabView {
            CatView(favoritesVM: favoritesVM)
                .tabItem {
                    Label("Головна", systemImage: "house.fill")
                }

            FavoritesView(viewModel: favoritesVM)
                .tabItem {
                    Label("Улюблені", systemImage: "heart.fill")
                }
        }
    }
}
