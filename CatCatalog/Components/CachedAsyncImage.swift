import SwiftUI

enum CachedAsyncImagePhase {
    case empty
    case success(Image)
    case failure(Error)
}

struct CachedAsyncImage<Content: View>: View {
    let url: URL
    let content: (CachedAsyncImagePhase) -> Content

    @State private var phase: CachedAsyncImagePhase = .empty
    @State private var task: Task<Void, Never>?

    init(url: URL, @ViewBuilder content: @escaping (CachedAsyncImagePhase) -> Content) {
        self.url = url
        self.content = content
    }

    var body: some View {
        content(phase)
            .onAppear { startLoad() }
            .onChange(of: url) { _, _ in startLoad() }
            .onDisappear { task?.cancel() }
    }

    private func startLoad() {
        task?.cancel()
        phase = .empty

        task = Task {
            do {
                var request = URLRequest(url: url)
                request.cachePolicy = .returnCacheDataElseLoad

                let (data, response) = try await URLSession.shared.data(for: request)
                if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                    throw URLError(.badServerResponse)
                }
                guard let uiImage = UIImage(data: data) else {
                    throw URLError(.cannotDecodeContentData)
                }

                await MainActor.run { phase = .success(Image(uiImage: uiImage)) }
            } catch {
                if Task.isCancelled { return }
                await MainActor.run { phase = .failure(error) }
            }
        }
    }
}
