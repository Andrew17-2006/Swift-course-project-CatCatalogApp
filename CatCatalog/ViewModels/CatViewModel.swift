import SwiftUI

@MainActor
final class CatViewModel: ObservableObject {
    @Published private(set) var currentCat: CatImage?
    @Published var displayedURL: URL?
    @Published var transitionID = UUID()
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service: CatServiceProtocol
    private let favoritesVM: FavoritesViewModel

    init(service: CatServiceProtocol = CatService(),
         favoritesVM: FavoritesViewModel) {
        self.service = service
        self.favoritesVM = favoritesVM
    }

    func loadRandomCat() async {
        isLoading = true
        errorMessage = nil

        do {
            let cat = try await service.fetchRandomCat()
            let url = URL(string: cat.url)

            withAnimation(.easeInOut(duration: 0.22)) {
                currentCat = cat
                displayedURL = url
                transitionID = UUID()
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func toggleFavorite() {
        guard let cat = currentCat else { return }
        favoritesVM.toggle(
            id: cat.id,
            url: cat.url,
            breed: cat.breeds?.first
        )
        objectWillChange.send()
    }

    var isCurrentFavorite: Bool {
        guard let cat = currentCat else { return false }
        return favoritesVM.isFavorite(id: cat.id)
    }
}
