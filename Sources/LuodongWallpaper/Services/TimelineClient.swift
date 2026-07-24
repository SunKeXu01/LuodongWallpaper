import Foundation

enum TimelineError: LocalizedError {
    case invalidResponse
    case server(statusCode: Int)
    case rejected(message: String)
    case invalidPayload

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            "拾光接口返回了无效响应。"
        case let .server(statusCode):
            "拾光接口请求失败（HTTP \(statusCode)）。"
        case let .rejected(message):
            message.isEmpty ? "拾光接口拒绝了请求。" : message
        case .invalidPayload:
            "无法解析拾光接口返回的数据。"
        }
    }
}

actor TimelineClient: WallpaperProvider {
    nonisolated let id: WallpaperProviderID = .timeline

    private let session: URLSession
    private let decoder = JSONDecoder()

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetch(
        options: SearchOptions,
        cursor: String?,
        context: ProviderContext
    ) async throws -> WallpaperPage {
        do {
            return try await fetchGallery(options: options, cursor: cursor, context: context)
        } catch TimelineError.rejected where cursor == nil {
            let wallpaper = try await fetchToday(feed: options.timelineFeed)
            return WallpaperPage(wallpapers: [wallpaper], nextCursor: nil)
        }
    }

    private func fetchGallery(
        options: SearchOptions,
        cursor: String?,
        context: ProviderContext
    ) async throws -> WallpaperPage {
        let cursorParts = cursor?.split(separator: "|", maxSplits: 1).map(String.init) ?? []
        let pageBoundary = cursorParts.first
        let seed = cursorParts.count > 1
            ? cursorParts[1]
            : String(Int(Date().timeIntervalSince1970 * 1_000))

        var components = URLComponents(
            string: "https://api.nguaduot.cn/\(options.timelineFeed.rawValue)/v4"
        )
        var queryItems = [
            URLQueryItem(name: "order", value: timelineOrder(for: options.sorting)),
            URLQueryItem(name: "seed", value: seed)
        ]
        if let pageBoundary {
            queryItems.append(URLQueryItem(name: "no", value: pageBoundary))
        }
        if !options.timelineCategory.rawValue.isEmpty {
            queryItems.append(
                URLQueryItem(name: "catewhat", value: options.timelineCategory.rawValue)
            )
        }
        components?.queryItems = queryItems
        guard let url = components?.url else {
            throw TimelineError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 30
        request.setValue(context.timelineClientKey, forHTTPHeaderField: "Timeline-Client")
        request.setValue(context.timelineDeviceID, forHTTPHeaderField: "Timeline-Device")
        request.setValue("LuodongWallpaper/0.1 (macOS)", forHTTPHeaderField: "User-Agent")

        let response: TimelineGalleryResponse = try await perform(request)
        guard response.status == 1 else {
            throw TimelineError.rejected(message: response.msg)
        }
        let wallpapers = response.data.map { $0.wallpaper(feed: options.timelineFeed) }
        let nextCursor = response.data.last.map {
            "\(max($0.no - 1, 0))|\(seed)"
        }
        return WallpaperPage(
            wallpapers: wallpapers,
            nextCursor: wallpapers.isEmpty ? nil : nextCursor
        )
    }

    private func fetchToday(feed: TimelineFeed) async throws -> Wallpaper {
        guard let url = URL(
            string: "https://api.nguaduot.cn/\(feed.rawValue)/today?json=1"
        ) else {
            throw TimelineError.invalidResponse
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 30
        request.setValue("LuodongWallpaper/0.1 (macOS)", forHTTPHeaderField: "User-Agent")
        let response: TimelineSingleResponse = try await perform(request)
        guard response.status == 1, let data = response.data else {
            throw TimelineError.rejected(message: response.msg)
        }
        return data.wallpaper(feed: feed)
    }

    private func perform<Response: Decodable>(_ request: URLRequest) async throws -> Response {
        let (data, rawResponse) = try await session.data(for: request)
        guard let response = rawResponse as? HTTPURLResponse else {
            throw TimelineError.invalidResponse
        }
        guard (200 ... 299).contains(response.statusCode) else {
            throw TimelineError.server(statusCode: response.statusCode)
        }
        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw TimelineError.invalidPayload
        }
    }

    private func timelineOrder(for sorting: WallpaperSorting) -> String {
        switch sorting {
        case .dateAdded: "date"
        case .random: "random"
        default: "score"
        }
    }
}

private struct TimelineGalleryResponse: Decodable {
    let status: Int
    let msg: String
    let data: [TimelineImage]
}

private struct TimelineSingleResponse: Decodable {
    let status: Int
    let msg: String
    let data: TimelineImage?
}

private struct TimelineImage: Decodable {
    let id: String
    let no: Int
    let reldate: String
    let title: String?
    let story: String?
    let copyright: String?
    let copyrightrich: String?
    let rawprovider: String?
    let srcurl: String?
    let imgurl: URL
    let thumburl: URL
    let catehow: String?
    let catewhat: String?
    let width: Int
    let height: Int
    let size: Int
    let ext: String
    let timestamp: String?
    let blink: Int?
    let score: Double?

    func wallpaper(feed: TimelineFeed) -> Wallpaper {
        let sourceURL = URL(string: srcurl ?? "")
            ?? URL(string: "https://gallery.timeline.ink/feed/\(feed.rawValue)")!
        let ratioValue = height == 0 ? 0 : Double(width) / Double(height)
        let mimeType = ext.lowercased() == ".png" ? "image/png" : "image/jpeg"
        let richAuthor = copyrightrich ?? ""
        let author = richAuthor.isEmpty ? (copyright ?? "拾光壁纸") : richAuthor
        let categoryHow = catehow ?? ""
        let categoryWhat = catewhat ?? ""
        let timestampValue = timestamp ?? ""
        let providerID = rawprovider ?? feed.rawValue
        let originalURL = TimelineURLDecryptor.decrypt(imgurl, provider: providerID)
        let thumbnailURL = TimelineURLDecryptor.decrypt(thumburl, provider: providerID)

        return Wallpaper(
            id: "timeline-\(feed.rawValue)-\(id)",
            url: sourceURL,
            shortURL: sourceURL,
            views: blink ?? 0,
            favorites: max(Int(score ?? 0), 0),
            source: author,
            purity: "sfw",
            category: categoryWhat.isEmpty ? categoryHow : categoryWhat,
            dimensionX: width,
            dimensionY: height,
            resolution: "\(width)x\(height)",
            ratio: String(format: "%.2f", ratioValue),
            fileSize: size,
            fileType: mimeType,
            createdAt: timestampValue.isEmpty ? reldate : timestampValue,
            colors: [],
            path: originalURL,
            thumbs: Wallpaper.Thumbnails(
                large: thumbnailURL,
                original: thumbnailURL,
                small: thumbnailURL
            )
        )
    }
}
