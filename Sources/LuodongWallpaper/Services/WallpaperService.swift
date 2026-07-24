import AppKit
import Foundation

@MainActor
final class WallpaperService {
    private let workspace = NSWorkspace.shared

    func set(_ fileURL: URL, for screen: NSScreen) throws {
        let options: [NSWorkspace.DesktopImageOptionKey: Any] = [
            .imageScaling: NSImageScaling.scaleProportionallyUpOrDown.rawValue,
            .allowClipping: true,
            .fillColor: NSColor.black
        ]
        try workspace.setDesktopImageURL(fileURL, for: screen, options: options)
    }

    func setForAllScreens(_ fileURL: URL) throws {
        for screen in NSScreen.screens {
            try set(fileURL, for: screen)
        }
    }

    func setForMainScreen(_ fileURL: URL) throws {
        guard let screen = NSScreen.main ?? NSScreen.screens.first else { return }
        try set(fileURL, for: screen)
    }
}
