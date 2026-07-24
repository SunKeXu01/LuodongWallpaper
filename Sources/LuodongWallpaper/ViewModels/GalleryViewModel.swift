import AppKit
import Combine
import Foundation

enum GalleryMode {
    case browse
    case favorites
    case history
}

@MainActor
final class GalleryViewModel: ObservableObject {
    @Published var wallpapers: [Wallpaper] = []
    @Published var searchOptions = SearchOptions()
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var statusMessage: String?
    @Published var selectedWallpaper: Wallpaper?
    @Published var mode: GalleryMode = .browse
    @Published private(set) var nextAutoRotationDate: Date?
    @Published var providerID: WallpaperProviderID {
        didSet {
            settings.selectedProvider = providerID
        }
    }

    private let providers: [WallpaperProviderID: any WallpaperProvider]
    private let cache: ImageCache
    private let wallpaperService: WallpaperService
    private let favorites: FavoritesStore
    private let history: HistoryStore
    private let settings: SettingsStore
    private var nextCursor: String? = "1"
    private var hasLoadedFirstPage = false
    private var autoRotateTimer: Timer?

    init(
        providers: [WallpaperProviderID: any WallpaperProvider],
        cache: ImageCache,
        wallpaperService: WallpaperService,
        favorites: FavoritesStore,
        history: HistoryStore,
        settings: SettingsStore
    ) {
        self.providers = providers
        self.cache = cache
        self.wallpaperService = wallpaperService
        self.favorites = favorites
        self.history = history
        self.settings = settings
        providerID = settings.selectedProvider
        configureAutoRotation()
    }

    var displayedWallpapers: [Wallpaper] {
        switch mode {
        case .browse: wallpapers
        case .favorites: favorites.wallpapers
        case .history: history.wallpapers
        }
    }

    func loadFirstPage() async {
        nextCursor = providerID == .wallhaven ? "1" : nil
        hasLoadedFirstPage = false
        wallpapers = []
        await loadNextPage()
    }

    func loadNextPage() async {
        guard !isLoading else { return }
        if hasLoadedFirstPage, nextCursor == nil { return }
        guard let provider = providers[providerID] else {
            errorMessage = "找不到所选图源。"
            return
        }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let context = ProviderContext(
                timelineClientKey: settings.timelineClientKey,
                timelineDeviceID: settings.timelineDeviceID
            )
            let response = try await provider.fetch(
                options: searchOptions,
                cursor: nextCursor,
                context: context
            )
            wallpapers.append(contentsOf: response.wallpapers.filter { item in
                !wallpapers.contains(where: { $0.id == item.id })
            })
            nextCursor = response.nextCursor
            hasLoadedFirstPage = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggleFavorite(_ wallpaper: Wallpaper) {
        favorites.toggle(wallpaper)
        objectWillChange.send()
    }

    func isFavorite(_ wallpaper: Wallpaper) -> Bool {
        favorites.contains(wallpaper)
    }

    func applyWallpaper(_ wallpaper: Wallpaper) async {
        statusMessage = "正在下载原图…"
        do {
            let fileURL = try await cache.localURL(for: wallpaper)
            if settings.applyToAllScreens {
                try wallpaperService.setForAllScreens(fileURL)
            } else {
                try wallpaperService.setForMainScreen(fileURL)
            }
            history.record(wallpaper)
            objectWillChange.send()
            statusMessage = "已设置为桌面壁纸"
        } catch {
            errorMessage = error.localizedDescription
            statusMessage = nil
        }
    }

    func applyRandomWallpaper() async {
        let source = displayedWallpapers
        guard let wallpaper = source.randomElement() else {
            await loadFirstPage()
            guard let wallpaper = wallpapers.randomElement() else { return }
            await applyWallpaper(wallpaper)
            return
        }
        await applyWallpaper(wallpaper)
    }

    func download(_ wallpaper: Wallpaper) async {
        do {
            let cachedURL = try await cache.localURL(for: wallpaper)
            let panel = NSSavePanel()
            panel.nameFieldStringValue = cachedURL.lastPathComponent
            panel.allowedContentTypes = wallpaper.fileType == "image/png" ? [.png] : [.jpeg]
            guard panel.runModal() == .OK, let destination = panel.url else { return }
            let manager = FileManager.default
            if manager.fileExists(atPath: destination.path) {
                try manager.removeItem(at: destination)
            }
            try manager.copyItem(at: cachedURL, to: destination)
            statusMessage = "图片已保存"
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func openSource(_ wallpaper: Wallpaper) {
        NSWorkspace.shared.open(wallpaper.url)
    }

    func configureAutoRotation() {
        autoRotateTimer?.invalidate()
        autoRotateTimer = nil
        nextAutoRotationDate = nil
        guard settings.autoRotateEnabled else { return }

        let interval = max(settings.autoRotateHours * 3600, 60)
        nextAutoRotationDate = Date().addingTimeInterval(interval)
        autoRotateTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                await self?.applyRandomWallpaper()
                self?.nextAutoRotationDate = Date().addingTimeInterval(interval)
            }
        }
    }

    func changeWallpaperNow() async {
        await applyRandomWallpaper()
        if settings.autoRotateEnabled {
            configureAutoRotation()
        }
    }
}
