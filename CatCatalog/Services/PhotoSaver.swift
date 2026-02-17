import UIKit
import Photos

enum PhotoSaverError: LocalizedError {
    case noPermission

    var errorDescription: String? {
        "Немає доступу до Фото. Дозволь доступ у налаштуваннях."
    }
}

final class PhotoSaver {
    static func saveImage(from url: URL) async throws {
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let image = UIImage(data: data) else {
            throw URLError(.cannotDecodeContentData)
        }

        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)

        guard status == .authorized || status == .limited else {
            throw PhotoSaverError.noPermission
        }

        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
    }
}
