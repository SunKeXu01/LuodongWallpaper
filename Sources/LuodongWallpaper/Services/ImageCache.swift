import AppKit
import Foundation

enum ImageCacheError: LocalizedError {
    case invalidResponse
    case invalidImage

    var errorDescription: String? {
        switch self {
        case .invalidResponse: "图片下载失败。"
        case .invalidImage: "下载内容不是有效图片。"
        }
    }
}

actor ImageCache {
    private static let defaultMaximumBytes: Int64 = 2 * 1_024 * 1_024 * 1_024

    private let fileManager: FileManager
    private let rootURL: URL
    private let maximumBytes: Int64

    init(
        fileManager: FileManager = .default,
        maximumBytes: Int64 = ImageCache.defaultMaximumBytes
    ) {
        self.fileManager = fileManager
        self.maximumBytes = maximumBytes
        let support = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        rootURL = support
            .appendingPathComponent("LuodongWallpaper", isDirectory: true)
            .appendingPathComponent("Wallpapers", isDirectory: true)
    }

    func localURL(for wallpaper: Wallpaper) async throws -> URL {
        try ensureDirectory()
        let destination = rootURL.appendingPathComponent(filename(for: wallpaper))
        if fileManager.fileExists(atPath: destination.path) {
            try fileManager.setAttributes([.modificationDate: Date()], ofItemAtPath: destination.path)
            return destination
        }

        var request = URLRequest(url: wallpaper.path)
        request.timeoutInterval = 60
        request.setValue("LuodongWallpaper/0.1 (macOS)", forHTTPHeaderField: "User-Agent")
        let (temporaryURL, response) = try await URLSession.shared.download(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200 ... 299).contains(httpResponse.statusCode) else {
            throw ImageCacheError.invalidResponse
        }
        guard NSImage(contentsOf: temporaryURL) != nil else {
            throw ImageCacheError.invalidImage
        }

        do {
            try fileManager.moveItem(at: temporaryURL, to: destination)
        } catch CocoaError.fileWriteFileExists {
            return destination
        }
        try trimIfNeeded(protecting: destination)
        return destination
    }

    func clear(excluding protectedURLs: Set<URL> = []) throws {
        guard fileManager.fileExists(atPath: rootURL.path) else { return }
        let urls = try fileManager.contentsOfDirectory(
            at: rootURL,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        )
        for url in urls where !protectedURLs.contains(url) {
            try? fileManager.removeItem(at: url)
        }
    }

    func cacheSize() throws -> Int64 {
        guard fileManager.fileExists(atPath: rootURL.path) else { return 0 }
        let keys: Set<URLResourceKey> = [.isRegularFileKey, .fileSizeKey]
        let enumerator = fileManager.enumerator(
            at: rootURL,
            includingPropertiesForKeys: Array(keys),
            options: [.skipsHiddenFiles]
        )
        var total: Int64 = 0
        while let url = enumerator?.nextObject() as? URL {
            let values = try url.resourceValues(forKeys: keys)
            if values.isRegularFile == true {
                total += Int64(values.fileSize ?? 0)
            }
        }
        return total
    }

    private func ensureDirectory() throws {
        try fileManager.createDirectory(at: rootURL, withIntermediateDirectories: true)
    }

    private func trimIfNeeded(protecting protectedURL: URL) throws {
        let keys: Set<URLResourceKey> = [.isRegularFileKey, .fileSizeKey, .contentModificationDateKey]
        let urls = try fileManager.contentsOfDirectory(
            at: rootURL,
            includingPropertiesForKeys: Array(keys),
            options: [.skipsHiddenFiles]
        )

        var files: [(url: URL, size: Int64, date: Date)] = []
        var total: Int64 = 0
        for url in urls {
            let values = try url.resourceValues(forKeys: keys)
            guard values.isRegularFile == true else { continue }
            let size = Int64(values.fileSize ?? 0)
            total += size
            files.append((url, size, values.contentModificationDate ?? .distantPast))
        }

        guard total > maximumBytes else { return }
        for file in files.sorted(by: { $0.date < $1.date }) where file.url != protectedURL {
            try? fileManager.removeItem(at: file.url)
            total -= file.size
            if total <= maximumBytes { break }
        }
    }

    private func filename(for wallpaper: Wallpaper) -> String {
        let extensionName = wallpaper.fileType == "image/png" ? "png" : "jpg"
        return "wallhaven-\(wallpaper.id).\(extensionName)"
    }
}
