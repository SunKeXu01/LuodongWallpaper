import Foundation

enum WallpaperProviderID: String, CaseIterable, Codable, Identifiable, Sendable {
    case wallhaven
    case timeline

    var id: String { rawValue }

    var title: String {
        switch self {
        case .wallhaven: "Wallhaven"
        case .timeline: "拾光壁纸"
        }
    }
}

struct ProviderContext: Sendable {
    let timelineClientKey: String
    let timelineDeviceID: String
}

struct WallpaperPage: Sendable {
    let wallpapers: [Wallpaper]
    let nextCursor: String?
}

protocol WallpaperProvider: Sendable {
    var id: WallpaperProviderID { get }

    func fetch(
        options: SearchOptions,
        cursor: String?,
        context: ProviderContext
    ) async throws -> WallpaperPage
}
