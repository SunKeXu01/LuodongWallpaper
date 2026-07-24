import Foundation

enum WallhavenError: LocalizedError {
    case invalidResponse
    case server(statusCode: Int)
    case invalidPayload

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            "Wallhaven 返回了无效响应。"
        case let .server(statusCode):
            "Wallhaven 请求失败（HTTP \(statusCode)）。"
        case .invalidPayload:
            "无法解析 Wallhaven 返回的数据。"
        }
    }
}

actor WallhavenClient: WallpaperProvider {
    nonisolated let id: WallpaperProviderID = .wallhaven

    private let session: URLSession
    private let decoder: JSONDecoder

    init(session: URLSession = .shared) {
        self.session = session
        decoder = JSONDecoder()
    }

    func search(options: SearchOptions, page: Int) async throws -> WallhavenSearchResponse {
        var components = URLComponents(string: "https://wallhaven.cc/api/v1/search")
        var queryItems = [
            URLQueryItem(name: "categories", value: options.category.rawValue),
            URLQueryItem(name: "purity", value: "100"),
            URLQueryItem(name: "sorting", value: options.sorting.rawValue),
            URLQueryItem(name: "order", value: "desc"),
            URLQueryItem(name: "atleast", value: options.minimumResolution),
            URLQueryItem(name: "page", value: String(page))
        ]

        if !options.query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            queryItems.append(URLQueryItem(name: "q", value: options.query))
        }
        if !options.ratio.rawValue.isEmpty {
            queryItems.append(URLQueryItem(name: "ratios", value: options.ratio.rawValue))
        }
        if options.sorting == .toplist {
            queryItems.append(URLQueryItem(name: "topRange", value: options.topRange))
        }

        components?.queryItems = queryItems
        guard let url = components?.url else {
            throw WallhavenError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 30
        request.setValue("LuodongWallpaper/0.1 (macOS)", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw WallhavenError.invalidResponse
        }
        guard (200 ... 299).contains(httpResponse.statusCode) else {
            throw WallhavenError.server(statusCode: httpResponse.statusCode)
        }

        do {
            return try decoder.decode(WallhavenSearchResponse.self, from: data)
        } catch {
            throw WallhavenError.invalidPayload
        }
    }

    func fetch(
        options: SearchOptions,
        cursor: String?,
        context: ProviderContext
    ) async throws -> WallpaperPage {
        let page = Int(cursor ?? "1") ?? 1
        let response = try await search(options: options, page: page)
        let nextCursor = response.meta.currentPage < response.meta.lastPage
            ? String(response.meta.currentPage + 1)
            : nil
        return WallpaperPage(wallpapers: response.data, nextCursor: nextCursor)
    }
}
