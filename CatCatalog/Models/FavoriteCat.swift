import Foundation

struct FavoriteCat: Codable, Identifiable, Equatable {
    let id: String
    let url: String
    let dateAdded: Date
    let breed: Breed?
}
