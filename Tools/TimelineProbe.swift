import Foundation

@main
struct TimelineProbe {
    static func main() async {
        let client = TimelineClient()
        var options = SearchOptions()
        options.timelineFeed = .glutton
        options.sorting = .dateAdded
        let context = ProviderContext(
            timelineClientKey: "6d8l97",
            timelineDeviceID: UUID().uuidString
                .replacingOccurrences(of: "-", with: "")
                .lowercased()
        )

        do {
            let page = try await client.fetch(
                options: options,
                cursor: nil,
                context: context
            )
            guard let first = page.wallpapers.first else {
                print("Timeline probe returned no wallpapers.")
                Foundation.exit(EXIT_FAILURE)
            }
            guard let cursor = page.nextCursor else {
                print("Timeline probe returned no pagination cursor.")
                Foundation.exit(EXIT_FAILURE)
            }
            let secondPage = try await client.fetch(
                options: options,
                cursor: cursor,
                context: context
            )
            let firstIDs = Set(page.wallpapers.map(\.id))
            let secondIDs = Set(secondPage.wallpapers.map(\.id))
            guard firstIDs.isDisjoint(with: secondIDs) else {
                print("Timeline probe found duplicate items across pages.")
                Foundation.exit(EXIT_FAILURE)
            }
            let (_, imageResponse) = try await URLSession.shared.data(
                from: first.thumbs.large
            )
            guard let httpResponse = imageResponse as? HTTPURLResponse,
                  (200 ... 299).contains(httpResponse.statusCode) else {
                print("Timeline probe could not load the decrypted thumbnail URL.")
                Foundation.exit(EXIT_FAILURE)
            }
            print(
                "Timeline probe OK: \(page.wallpapers.count)+\(secondPage.wallpapers.count) wallpapers, " +
                "first=\(first.id), \(first.resolution), next=\(secondPage.nextCursor ?? "none")"
            )
        } catch {
            print("Timeline probe failed: \(error.localizedDescription)")
            Foundation.exit(EXIT_FAILURE)
        }
    }
}
