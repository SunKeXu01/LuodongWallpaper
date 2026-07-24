import Combine
import Foundation

@MainActor
final class FavoritesStore: ObservableObject {
    @Published private(set) var wallpapers: [Wallpaper] = []

    private let fileURL: URL
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(fileManager: FileManager = .default) {
        let support = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let directory = support.appendingPathComponent("LuodongWallpaper", isDirectory: true)
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        fileURL = directory.appendingPathComponent("favorites.json")
        load()
    }

    func contains(_ wallpaper: Wallpaper) -> Bool {
        wallpapers.contains { $0.id == wallpaper.id }
    }

    func toggle(_ wallpaper: Wallpaper) {
        if let index = wallpapers.firstIndex(where: { $0.id == wallpaper.id }) {
            wallpapers.remove(at: index)
        } else {
            wallpapers.insert(wallpaper, at: 0)
        }
        save()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? decoder.decode([Wallpaper].self, from: data) else {
            return
        }
        wallpapers = decoded
    }

    private func save() {
        guard let data = try? encoder.encode(wallpapers) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
