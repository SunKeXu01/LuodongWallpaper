import SwiftUI

struct WallpaperDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var viewModel: GalleryViewModel
    let wallpaper: Wallpaper

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Color.black
                AsyncImage(url: wallpaper.path) { phase in
                    switch phase {
                    case let .success(image):
                        image
                            .resizable()
                            .scaledToFit()
                    case .failure:
                        EmptyStateView(title: "原图加载失败", systemImage: "wifi.exclamationmark")
                            .foregroundStyle(.white)
                    case .empty:
                        ProgressView("正在加载原图…")
                            .tint(.white)
                            .foregroundStyle(.white)
                    @unknown default:
                        EmptyView()
                    }
                }
                .padding(20)
            }

            HStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(wallpaper.resolution)
                        .font(.headline)
                    Text("\(wallpaper.megapixels) · \(wallpaper.formattedFileSize) · \(wallpaper.category.capitalized)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button {
                    viewModel.toggleFavorite(wallpaper)
                } label: {
                    Label(
                        viewModel.isFavorite(wallpaper) ? "已收藏" : "收藏",
                        systemImage: viewModel.isFavorite(wallpaper) ? "heart.fill" : "heart"
                    )
                }

                Button {
                    viewModel.openSource(wallpaper)
                } label: {
                    Label("来源", systemImage: "safari")
                }

                Button {
                    Task { await viewModel.download(wallpaper) }
                } label: {
                    Label("下载", systemImage: "square.and.arrow.down")
                }

                Button {
                    Task { await viewModel.applyWallpaper(wallpaper) }
                } label: {
                    Label("设为壁纸", systemImage: "desktopcomputer")
                }
                .buttonStyle(.borderedProminent)

                Button("完成") {
                    dismiss()
                }
            }
            .padding(16)
        }
        .frame(minWidth: 900, minHeight: 640)
    }
}
