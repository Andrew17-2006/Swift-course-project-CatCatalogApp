import SwiftUI

struct CatView: View {
    @ObservedObject var favoritesVM: FavoritesViewModel
    @StateObject private var viewModel: CatViewModel

    @State private var showFullScreen = false
    @State private var parallaxOffset: CGSize = .zero
    @State private var showPhotosAlert = false
    @State private var photosAlertMessage = ""
    @State private var needsSettings = false

    init(favoritesVM: FavoritesViewModel) {
        self.favoritesVM = favoritesVM
        _viewModel = StateObject(wrappedValue: CatViewModel(favoritesVM: favoritesVM))
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Коти 🐱")
                .navigationBarTitleDisplayMode(.large)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            Task {
                                guard let url = viewModel.displayedURL else { return }
                                do {
                                    try await PhotoSaver.saveImage(from: url)
                                    photosAlertMessage = "Фото збережено ✅"
                                    needsSettings = false
                                } catch {
                                    photosAlertMessage = error.localizedDescription
                                    needsSettings = error.localizedDescription.lowercased().contains("permission")
                                }
                                showPhotosAlert = true
                            }
                        } label: {
                            Image(systemName: "square.and.arrow.down")
                        }
                    }

                    ToolbarItem(placement: .topBarTrailing) {
                        if let cat = viewModel.currentCat,
                           let url = URL(string: cat.url) {
                            NavigationLink {
                                CatDetailView(
                                    catId: cat.id,
                                    imageURL: url,
                                    breed: cat.breeds?.first,
                                    favoritesVM: favoritesVM
                                )
                            } label: {
                                Image(systemName: "info.circle")
                            }
                        }
                    }
                }
                .alert("Фото", isPresented: $showPhotosAlert) {
                    if needsSettings {
                        Button("Налаштування") { openSettings() }
                        Button("Скасувати", role: .cancel) { }
                    } else {
                        Button("OK", role: .cancel) { }
                    }
                } message: {
                    Text(photosAlertMessage)
                }
                .safeAreaInset(edge: .bottom) { bottomBar }
                .task {
                    if viewModel.currentCat == nil {
                        await viewModel.loadRandomCat()
                    }
                }
        }
    }

    private var content: some View {
        GeometryReader { proxy in
            VStack {
                Spacer(minLength: 12)

                if let url = viewModel.displayedURL {
                    CachedAsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                                .shadow(color: .black.opacity(0.15), radius: 10, x: 0, y: 5)
                                .offset(x: parallaxOffset.width * 0.08,
                                        y: parallaxOffset.height * 0.08)
                                .frame(maxWidth: proxy.size.width - 32,
                                       maxHeight: proxy.size.height - 24)
                                .padding(.horizontal, 16)
                                .id(viewModel.transitionID)
                                .transition(.asymmetric(
                                    insertion: .opacity.combined(with: .scale(scale: 0.95)),
                                    removal: .opacity.combined(with: .scale(scale: 1.05))
                                ))
                                .onTapGesture { showFullScreen = true }
                                .simultaneousGesture(
                                    DragGesture(minimumDistance: 0)
                                        .onChanged { parallaxOffset = $0.translation }
                                        .onEnded { _ in
                                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                                                parallaxOffset = .zero
                                            }
                                        }
                                )

                        case .failure:
                            VStack(spacing: 12) {
                                Image(systemName: "exclamationmark.triangle")
                                    .font(.system(size: 40))
                                    .foregroundStyle(.red)
                                Text("Помилка завантаження")
                                    .foregroundStyle(.secondary)
                            }

                        case .empty:
                            ProgressView()
                        }
                    }
                } else {
                    ProgressView()
                }

                Spacer(minLength: 12)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .fullScreenCover(isPresented: $showFullScreen) {
            FullscreenImageView(url: viewModel.displayedURL, isPresented: $showFullScreen)
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 12) {
            Button {
                Task { await viewModel.loadRandomCat() }
            } label: {
                Label("Наступний", systemImage: "arrow.clockwise")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.isLoading)

            Button {
                viewModel.toggleFavorite()
            } label: {
                Label(
                    viewModel.isCurrentFavorite ? "В улюблених" : "Додати",
                    systemImage: viewModel.isCurrentFavorite ? "heart.fill" : "heart"
                )
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
        }
        .padding(.horizontal)
        .padding(.top, 10)
        .padding(.bottom, 10)
        .background(.ultraThinMaterial)
    }

    private func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}
