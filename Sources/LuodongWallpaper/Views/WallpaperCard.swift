import SwiftUI

struct WallpaperCard: View {
    @EnvironmentObject private var viewModel: GalleryViewModel
    let wallpaper: Wallpaper

    var body: some View {
        ZStack(alignment: .bottom) {
            AsyncImage(url: wallpaper.thumbs.large) { phase in
                switch phase {
                case let .success(image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    EmptyStateView(title: "无法加载", systemImage: "photo")
                case .empty:
                    ZStack {
                        Color.secondary.opacity(0.12)
                        ProgressView()
                    }
                @unknown default:
                    Color.secondary.opacity(0.12)
                }
            }
            .frame(height: 190)
            .clipped()

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(wallpaper.resolution)
                        .font(.caption.weight(.semibold))
                    Text("\(wallpaper.category.capitalized) · \(wallpaper.formattedFileSize)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Button {
                    viewModel.toggleFavorite(wallpaper)
                } label: {
                    Image(systemName: viewModel.isFavorite(wallpaper) ? "heart.fill" : "heart")
                        .foregroundStyle(viewModel.isFavorite(wallpaper) ? .red : .primary)
                }
                .buttonStyle(.plain)
            }
            .padding(10)
            .background(.ultraThinMaterial)
        }
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(.quaternary)
        }
        .contentShape(RoundedRectangle(cornerRadius: 12))
    }
}
