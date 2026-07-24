import Foundation

struct Wallpaper: Codable, Identifiable, Hashable, Sendable {
    struct Thumbnails: Codable, Hashable, Sendable {
        let large: URL
        let original: URL
        let small: URL
    }

    let id: String
    let url: URL
    let shortURL: URL
    let views: Int
    let favorites: Int
    let source: String
    let purity: String
    let category: String
    let dimensionX: Int
    let dimensionY: Int
    let resolution: String
    let ratio: String
    let fileSize: Int
    let fileType: String
    let createdAt: String
    let colors: [String]
    let path: URL
    let thumbs: Thumbnails

    enum CodingKeys: String, CodingKey {
        case id, url, views, favorites, source, purity, category, resolution, ratio, colors, path, thumbs
        case shortURL = "short_url"
        case dimensionX = "dimension_x"
        case dimensionY = "dimension_y"
        case fileSize = "file_size"
        case fileType = "file_type"
        case createdAt = "created_at"
    }

    var displaySource: String {
        source.isEmpty ? "Wallhaven" : source
    }

    var megapixels: String {
        let value = Double(dimensionX * dimensionY) / 1_000_000
        return String(format: "%.1f MP", value)
    }

    var formattedFileSize: String {
        ByteCountFormatter.string(fromByteCount: Int64(fileSize), countStyle: .file)
    }
}

struct WallhavenSearchResponse: Codable, Sendable {
    struct Metadata: Codable, Sendable {
        let currentPage: Int
        let lastPage: Int
        let perPage: Int
        let total: Int
        let query: String?
        let seed: String?

        enum CodingKeys: String, CodingKey {
            case query, seed, total
            case currentPage = "current_page"
            case lastPage = "last_page"
            case perPage = "per_page"
        }
    }

    let data: [Wallpaper]
    let meta: Metadata
}
