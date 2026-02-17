import SwiftUI

struct CatDetailView: View {
    let catId: String
    let imageURL: URL?
    let breed: Breed?
    @ObservedObject var favoritesVM: FavoritesViewModel
    
    @State private var showPhotosAlert = false
    @State private var photosAlertMessage = ""
    @State private var showFullScreen = false

    private var isFavorite: Bool {
        favoritesVM.isFavorite(id: catId)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let imageURL {
                    ZStack(alignment: .bottomTrailing) {
                        CachedAsyncImage(url: imageURL) { phase in
                            switch phase {
                            case .success(let img):
                                img.resizable()
                                    .scaledToFit()
                                    .clipShape(RoundedRectangle(cornerRadius: 18))
                                    .shadow(radius: 10)
                                    .padding(.horizontal)
                                    .onTapGesture { showFullScreen = true }
                            case .failure:
                                Text("Не вдалося завантажити фото")
                                    .foregroundStyle(.secondary)
                                    .padding()
                            case .empty:
                                ProgressView().padding()
                            }
                        }

                        Button {
                            favoritesVM.toggle(
                                id: catId,
                                url: imageURL.absoluteString,
                                breed: breed
                            )
                        } label: {
                            Label(
                                isFavorite ? "В улюблених" : "Додати в улюблені",
                                systemImage: isFavorite ? "heart.fill" : "heart"
                            )
                            .font(.subheadline.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .padding(16)
                        }
                    }
                }

                if let b = breed {
                    Text(b.name).font(.title).bold().padding(.horizontal)

                    if let origin = b.origin {
                        Label("Походження: \(origin)", systemImage: "map")
                            .padding(.horizontal)
                    }
                    if let life = b.lifeSpan {
                        Label("Тривалість життя: \(life) років", systemImage: "heart.text.square")
                            .padding(.horizontal)
                    }
                    if let temp = b.temperament {
                        Text("Темперамент: \(temp)")
                            .foregroundStyle(.secondary)
                            .padding(.horizontal)
                    }
                    if let desc = b.description {
                        Text(desc)
                            .padding(.horizontal)
                            .padding(.top, 8)
                    }
                } else {
                    Text("Інформація про породу відсутня")
                        .foregroundStyle(.secondary)
                        .padding(.horizontal)
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("Деталі")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task {
                        guard let url = imageURL else { return }
                        do {
                            try await PhotoSaver.saveImage(from: url)
                            photosAlertMessage = "Фото збережено ✅"
                        } catch {
                            photosAlertMessage = error.localizedDescription
                        }
                        showPhotosAlert = true
                    }
                } label: {
                    Image(systemName: "square.and.arrow.down")
                }
                .disabled(imageURL == nil)
            }
        }
        .alert("Фото", isPresented: $showPhotosAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(photosAlertMessage)
        }
        .fullScreenCover(isPresented: $showFullScreen) {
            FullscreenImageView(url: imageURL, isPresented: $showFullScreen)
        }
    }
}
