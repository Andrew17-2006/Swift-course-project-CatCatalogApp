import SwiftUI

struct FavoritesView: View {
    @ObservedObject var viewModel: FavoritesViewModel

    var body: some View {
        NavigationStack {
            List {
                if viewModel.favorites.isEmpty {
                    ContentUnavailableView("Немає улюблених котів", systemImage: "heart.slash")
                } else {
                    ForEach(viewModel.favorites) { item in
                        NavigationLink {
                            CatDetailView(
                                catId: item.id,
                                imageURL: URL(string: item.url),
                                breed: item.breed,
                                favoritesVM: viewModel
                            )
                        } label: {
                            HStack(spacing: 12) {
                                if let url = URL(string: item.url) {
                                    CachedAsyncImage(url: url) { phase in
                                        switch phase {
                                        case .success(let image):
                                            image
                                                .resizable()
                                                .scaledToFill()

                                        case .failure:
                                            Image(systemName: "photo")
                                                .resizable()
                                                .scaledToFit()
                                                .padding(12)
                                                .foregroundStyle(.secondary)

                                        case .empty:
                                            ProgressView()
                                        }
                                    }
                                    .frame(width: 64, height: 64)
                                    .clipped()
                                    .cornerRadius(10)
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.breed?.name ?? "Невідома порода")
                                        .font(.subheadline)
                                        .bold()

                                    Text(item.dateAdded.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()
                            }
                            .padding(.vertical, 6)
                        }
                    }
                    .onDelete { indexSet in
                        viewModel.remove(at: indexSet)
                    }
                }
            }
            .navigationTitle("Улюблені коти")
        }
    }
}
