import Foundation

protocol CatServiceProtocol {
    func fetchRandomCat() async throws -> CatImage
}

final class CatService: CatServiceProtocol {
    private let apiKey = "live_4YYzNNZE1ImsJ8PGYMX7Snq8g98FvIdnNGHmPpN3wILUb9YwAYmOUDMcFiyPIJss"
    private let base = URL(string: "https://api.thecatapi.com/v1")!

    func fetchRandomCat() async throws -> CatImage {
        var comps = URLComponents(url: base.appendingPathComponent("images/search"), resolvingAgainstBaseURL: false)!
        comps.queryItems = [
            URLQueryItem(name: "limit", value: "1"),
            URLQueryItem(name: "has_breeds", value: "1")
        ]

        var request = URLRequest(url: comps.url!)
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")

        let (data, _) = try await URLSession.shared.data(for: request)
        let decoded = try JSONDecoder().decode([CatImage].self, from: data)

        guard let first = decoded.first else {
            throw URLError(.badServerResponse)
        }
        return first
    }
}
