import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var viewModel: GalleryViewModel
    @EnvironmentObject private var favorites: FavoritesStore
    @EnvironmentObject private var history: HistoryStore
    @State private var hasLoaded = false

    var body: some View {
        NavigationSplitView {
            FilterSidebar()
                .navigationSplitViewColumnWidth(min: 220, ideal: 250, max: 300)
        } detail: {
            gallery
                .toolbar {
                    ToolbarItemGroup {
                        Button {
                            viewModel.mode = viewModel.mode == .favorites ? .browse : .favorites
                        } label: {
                            Label(
                                viewModel.mode == .favorites ? "浏览图库" : "查看收藏",
                                systemImage: viewModel.mode == .favorites ? "photo.stack" : "heart"
                            )
                        }

                        Button {
                            viewModel.mode = viewModel.mode == .history ? .browse : .history
                        } label: {
                            Label(
                                viewModel.mode == .history ? "浏览图库" : "最近使用",
                                systemImage: viewModel.mode == .history ? "photo.stack" : "clock.arrow.circlepath"
                            )
                        }

                        Button {
                            Task { await viewModel.loadFirstPage() }
                        } label: {
                            Label("刷新", systemImage: "arrow.clockwise")
                        }
                        .disabled(viewModel.isLoading || viewModel.mode != .browse)
                    }
                }
        }
        .task {
            guard !hasLoaded else { return }
            hasLoaded = true
            await viewModel.loadFirstPage()
        }
        .sheet(item: $viewModel.selectedWallpaper) { wallpaper in
            WallpaperDetailView(wallpaper: wallpaper)
                .environmentObject(viewModel)
                .environmentObject(favorites)
        }
        .alert(
            "出现问题",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )
        ) {
            Button("好", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    @ViewBuilder
    private var gallery: some View {
        if viewModel.displayedWallpapers.isEmpty && viewModel.isLoading {
            ProgressView("正在获取 Wallhaven 壁纸…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if viewModel.displayedWallpapers.isEmpty {
            EmptyStateView(
                title: emptyTitle,
                systemImage: emptySystemImage,
                description: emptyDescription
            )
        } else {
            ScrollView {
                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 260), spacing: 16)],
                    spacing: 16
                ) {
                    ForEach(viewModel.displayedWallpapers) { wallpaper in
                        WallpaperCard(wallpaper: wallpaper)
                            .onTapGesture {
                                viewModel.selectedWallpaper = wallpaper
                            }
                    }

                    if viewModel.mode == .browse {
                        loadMoreButton
                    }
                }
                .padding(20)
            }
            .overlay(alignment: .bottom) {
                if let message = viewModel.statusMessage {
                    Text(message)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(.ultraThinMaterial, in: Capsule())
                        .padding()
                }
            }
            .navigationTitle(navigationTitle)
        }
    }

    private var navigationTitle: String {
        switch viewModel.mode {
        case .browse: "\(viewModel.providerID.title) · 发现壁纸"
        case .favorites: "我的收藏（\(favorites.wallpapers.count)）"
        case .history: "最近使用（\(history.wallpapers.count)）"
        }
    }

    private var emptyTitle: String {
        switch viewModel.mode {
        case .browse: "没有找到壁纸"
        case .favorites: "还没有收藏"
        case .history: "还没有使用记录"
        }
    }

    private var emptySystemImage: String {
        switch viewModel.mode {
        case .browse: "photo.badge.exclamationmark"
        case .favorites: "heart.slash"
        case .history: "clock.badge.questionmark"
        }
    }

    private var emptyDescription: String {
        switch viewModel.mode {
        case .browse: "请调整筛选条件后重试。"
        case .favorites: "在图库中点按心形按钮收藏壁纸。"
        case .history: "设置或自动更换壁纸后会在这里保留记录。"
        }
    }

    private var loadMoreButton: some View {
        Button {
            Task { await viewModel.loadNextPage() }
        } label: {
            if viewModel.isLoading {
                ProgressView()
                    .controlSize(.small)
            } else {
                Label("加载更多", systemImage: "chevron.down.circle")
            }
        }
        .buttonStyle(.bordered)
        .disabled(viewModel.isLoading)
        .frame(maxWidth: .infinity, minHeight: 72)
    }
}
