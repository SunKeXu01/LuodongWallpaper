import Combine
import Foundation

@MainActor
final class SettingsStore: ObservableObject {
    struct RotationIntervalOption: Identifiable {
        let hours: Double
        let title: String

        var id: Double { hours }
    }

    static let rotationIntervals = [
        RotationIntervalOption(hours: 0.25, title: "每 15 分钟"),
        RotationIntervalOption(hours: 0.5, title: "每 30 分钟"),
        RotationIntervalOption(hours: 1, title: "每小时"),
        RotationIntervalOption(hours: 2, title: "每 2 小时"),
        RotationIntervalOption(hours: 6, title: "每 6 小时"),
        RotationIntervalOption(hours: 12, title: "每 12 小时"),
        RotationIntervalOption(hours: 24, title: "每天")
    ]

    @Published var autoRotateEnabled: Bool {
        didSet { defaults.set(autoRotateEnabled, forKey: Keys.autoRotateEnabled) }
    }

    @Published var autoRotateHours: Double {
        didSet { defaults.set(autoRotateHours, forKey: Keys.autoRotateHours) }
    }

    @Published var applyToAllScreens: Bool {
        didSet { defaults.set(applyToAllScreens, forKey: Keys.applyToAllScreens) }
    }

    @Published var selectedProvider: WallpaperProviderID {
        didSet { defaults.set(selectedProvider.rawValue, forKey: Keys.selectedProvider) }
    }

    @Published var timelineClientKey: String {
        didSet { defaults.set(timelineClientKey, forKey: Keys.timelineClientKey) }
    }

    let timelineDeviceID: String

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        autoRotateEnabled = defaults.bool(forKey: Keys.autoRotateEnabled)
        let storedHours = defaults.double(forKey: Keys.autoRotateHours)
        autoRotateHours = storedHours == 0 ? 24 : storedHours
        applyToAllScreens = defaults.object(forKey: Keys.applyToAllScreens) as? Bool ?? true
        selectedProvider = WallpaperProviderID(
            rawValue: defaults.string(forKey: Keys.selectedProvider) ?? ""
        ) ?? .wallhaven
        timelineClientKey = defaults.string(forKey: Keys.timelineClientKey) ?? "6d8l97"

        if let storedDeviceID = defaults.string(forKey: Keys.timelineDeviceID),
           !storedDeviceID.isEmpty {
            timelineDeviceID = storedDeviceID
        } else {
            let generated = UUID().uuidString
                .replacingOccurrences(of: "-", with: "")
                .lowercased()
            timelineDeviceID = generated
            defaults.set(generated, forKey: Keys.timelineDeviceID)
        }
    }

    private enum Keys {
        static let autoRotateEnabled = "autoRotateEnabled"
        static let autoRotateHours = "autoRotateHours"
        static let applyToAllScreens = "applyToAllScreens"
        static let selectedProvider = "selectedProvider"
        static let timelineClientKey = "timelineClientKey"
        static let timelineDeviceID = "timelineDeviceID"
    }
}
