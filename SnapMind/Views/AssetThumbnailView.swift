import Photos
import SwiftUI

struct AssetThumbnailView: View {
    let asset: PHAsset
    var cornerRadius: CGFloat = 16

    @State private var image: UIImage?

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.secondary.opacity(0.12))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .task(id: asset.localIdentifier) {
            image = await PhotoLibraryService.shared.loadUIImageAsync(
                for: asset,
                targetSize: CGSize(width: 720, height: 720)
            )
        }
    }
}
