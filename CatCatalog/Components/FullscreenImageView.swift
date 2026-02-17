import SwiftUI

struct FullscreenImageView: View {
    let url: URL?
    @Binding var isPresented: Bool

    @State private var zoom: CGFloat = 1
    @State private var pan: CGSize = .zero
    @State private var lastPan: CGSize = .zero

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let url {
                CachedAsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .scaleEffect(zoom)
                            .offset(pan)
                            .gesture(
                                MagnificationGesture()
                                    .onChanged { value in
                                        zoom = min(max(value, 1), 4)
                                    }
                            )
                            .gesture(
                                DragGesture()
                                    .onChanged { value in
                                        pan = CGSize(
                                            width: lastPan.width + value.translation.width,
                                            height: lastPan.height + value.translation.height
                                        )
                                    }
                                    .onEnded { _ in
                                        lastPan = pan
                                    }
                            )
                            .onTapGesture(count: 2) {
                                withAnimation(.spring()) {
                                    if zoom > 1 {
                                        zoom = 1
                                        pan = .zero
                                        lastPan = .zero
                                    } else {
                                        zoom = 2
                                    }
                                }
                            }

                    case .failure:
                        Text("Не вдалося завантажити 😿")
                            .foregroundStyle(.white)
                    case .empty:
                        ProgressView().tint(.white)
                    }
                }
            }

            VStack {
                HStack {
                    Button {
                        isPresented = false
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(.white.opacity(0.9))
                            .padding()
                    }
                    Spacer()
                }
                Spacer()
            }
        }
    }
}
