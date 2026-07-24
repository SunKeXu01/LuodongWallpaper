import Combine
import Foundation

@MainActor
final class HistoryStore: ObservableObject {
    @Published private(set) var wallpapers: [Wallpaper] = []

    private let fileURL: URL
    private let maximumCount: Int
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    init(fileManager: FileManager = .default, maximumCount: Int = 100) {
        self.maximumCount = maximumCount
        let support = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        let directory = support.appendingPathComponent("LuodongWallpaper", isDirectory: true)
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        fileURL = directory.appendingPathComponent("history.json")
        load()
    }

    func record(_ wallpaper: Wallpaper) {
        wallpapers.removeAll { $0.id == wallpaper.id }
        wallpapers.insert(wallpaper, at: 0)
        if wallpapers.count > maximumCount {
            wallpapers.removeLast(wallpapers.count - maximumCount)
        }
        save()
    }

    func clear() {
        wallpapers = []
        save()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = try? decoder.decode([Wallpaper].self, from: data) else {
            return
        }
        wallpapers = Array(decoded.prefix(maximumCount))
    }

    private func save() {
        guard let data = try? encoder.encode(wallpapers) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
