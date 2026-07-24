import Foundation
import XCTest
@testable import LuodongWallpaper

final class WallhavenDecodingTests: XCTestCase {
    func decodesSearchResponse() throws {
        let json = """
        {
          "data": [{
            "id": "abc123",
            "url": "https://wallhaven.cc/w/abc123",
            "short_url": "https://whvn.cc/abc123",
            "views": 10,
            "favorites": 2,
            "source": "",
            "purity": "sfw",
            "category": "general",
            "dimension_x": 2560,
            "dimension_y": 1440,
            "resolution": "2560x1440",
            "ratio": "1.78",
            "file_size": 1000000,
            "file_type": "image/jpeg",
            "created_at": "2026-01-01 00:00:00",
            "colors": ["#000000"],
            "path": "https://w.wallhaven.cc/full/ab/wallhaven-abc123.jpg",
            "thumbs": {
              "large": "https://th.wallhaven.cc/lg/ab/abc123.jpg",
              "original": "https://th.wallhaven.cc/orig/ab/abc123.jpg",
              "small": "https://th.wallhaven.cc/small/ab/abc123.jpg"
            }
          }],
          "meta": {
            "current_page": 1,
            "last_page": 2,
            "per_page": 24,
            "total": 48,
            "query": null,
            "seed": null
          }
        }
        """

        let response = try JSONDecoder().decode(
            WallhavenSearchResponse.self,
            from: Data(json.utf8)
        )

        XCTAssertEqual(response.data.count, 1)
        XCTAssertEqual(response.data[0].id, "abc123")
        XCTAssertEqual(response.meta.lastPage, 2)
    }
}
