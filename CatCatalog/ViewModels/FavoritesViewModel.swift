import Foundation
import SwiftUI

@MainActor
final class FavoritesViewModel: ObservableObject {
    @Published private(set) var favorites: [FavoriteCat] = []

    private let key = "favorite_cats"

    init() {
        load()
    }

    func toggle(id: String, url: String, breed: Breed?) {
        if let index = favorites.firstIndex(where: { $0.id == id }) {
            favorites.remove(at: index)
        } else {
            favorites.insert(
                FavoriteCat(
                    id: id,
                    url: url,
                    dateAdded: Date(),
                    breed: breed
                ),
                at: 0
            )
        }
        persist()
    }

    func isFavorite(id: String) -> Bool {
        favorites.contains(where: { $0.id == id })
    }

    func remove(at offsets: IndexSet) {
        favorites.remove(atOffsets: offsets)
        persist()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key) else { return }
        favorites = (try? JSONDecoder().decode([FavoriteCat].self, from: data)) ?? []
    }

    private func persist() {
        let data = try? JSONEncoder().encode(favorites)
        UserDefaults.standard.set(data, forKey: key)
    }
}
