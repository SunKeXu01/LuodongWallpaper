import Foundation

enum WallpaperCategory: String, CaseIterable, Identifiable, Sendable {
    case all = "111"
    case general = "100"
    case anime = "010"
    case people = "001"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "全部"
        case .general: "综合"
        case .anime: "动漫"
        case .people: "人物"
        }
    }
}

enum WallpaperSorting: String, CaseIterable, Identifiable, Sendable {
    case toplist
    case dateAdded = "date_added"
    case favorites
    case views
    case random
    case relevance

    var id: String { rawValue }

    var title: String {
        switch self {
        case .toplist: "热门"
        case .dateAdded: "最新"
        case .favorites: "收藏最多"
        case .views: "浏览最多"
        case .random: "随机"
        case .relevance: "相关度"
        }
    }
}

enum WallpaperRatio: String, CaseIterable, Identifiable, Sendable {
    case any = ""
    case wide = "16x9"
    case standard = "16x10"
    case ultrawide = "21x9"
    case portrait = "9x16"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .any: "不限"
        case .wide: "16:9"
        case .standard: "16:10"
        case .ultrawide: "21:9"
        case .portrait: "9:16"
        }
    }
}

enum TimelineFeed: String, CaseIterable, Identifiable, Sendable {
    case glutton
    case snake
    case timeline
    case bing
    case spotlight
    case nasa
    case nasaimages
    case dpm

    var id: String { rawValue }

    var title: String {
        switch self {
        case .glutton: "周度精选"
        case .snake: "故纸堆"
        case .timeline: "拾光每日摄影"
        case .bing: "必应每日一图"
        case .spotlight: "Windows 聚焦"
        case .nasa: "NASA 每日天文"
        case .nasaimages: "NASA 影像库"
        case .dpm: "故宫博物院"
        }
    }
}

enum TimelineCategory: String, CaseIterable, Identifiable, Sendable {
    case all = ""
    case landscape
    case character
    case living
    case girl
    case general

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: "全部"
        case .landscape: "风光"
        case .character: "人物"
        case .living: "生灵"
        case .girl: "美女"
        case .general: "其他"
        }
    }
}

struct SearchOptions: Equatable, Sendable {
    var query = ""
    var category: WallpaperCategory = .all
    var sorting: WallpaperSorting = .toplist
    var minimumResolution = "1920x1080"
    var ratio: WallpaperRatio = .any
    var topRange = "1M"
    var timelineFeed: TimelineFeed = .glutton
    var timelineCategory: TimelineCategory = .all
}
