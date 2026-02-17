import Foundation

struct CatImage: Decodable, Identifiable {
    let id: String
    let url: String
    let breeds: [Breed]?
}

struct Breed: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let temperament: String?
    let origin: String?
    let description: String?
    let lifeSpan: String?

    enum CodingKeys: String, CodingKey {
        case id, name, temperament, origin, description
        case lifeSpan = "life_span"
    }
}
