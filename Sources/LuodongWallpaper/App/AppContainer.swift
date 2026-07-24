import Combine
import Foundation

@MainActor
final class AppContainer: ObservableObject {
    let favorites: FavoritesStore
    let history: HistoryStore
    let settings: SettingsStore
    let gallery: GalleryViewModel
    let cache: ImageCache
    let loginItem: LoginItemManager

    init() {
        let favorites = FavoritesStore()
        let history = HistoryStore()
        let settings = SettingsStore()
        let cache = ImageCache()
        self.favorites = favorites
        self.history = history
        self.settings = settings
        self.cache = cache
        loginItem = LoginItemManager()
        gallery = GalleryViewModel(
            providers: [
                .wallhaven: WallhavenClient(),
                .timeline: TimelineClient()
            ],
            cache: cache,
            wallpaperService: WallpaperService(),
            favorites: favorites,
            history: history,
            settings: settings
        )
    }
}
