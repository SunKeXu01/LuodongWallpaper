import SwiftUI

@main
struct LuodongWallpaperApp: App {
    @StateObject private var container = AppContainer()

    var body: some Scene {
        WindowGroup("Luodong Wallpaper", id: "main") {
            ContentView()
                .environmentObject(container)
                .environmentObject(container.gallery)
                .environmentObject(container.favorites)
                .environmentObject(container.history)
                .environmentObject(container.settings)
                .frame(minWidth: 980, minHeight: 640)
        }
        .windowStyle(.titleBar)
        .commands {
            CommandGroup(after: .newItem) {
                Button("刷新图库") {
                    Task { await container.gallery.loadFirstPage() }
                }
                .keyboardShortcut("r", modifiers: .command)

                Button("随机更换壁纸") {
                    Task { await container.gallery.applyRandomWallpaper() }
                }
                .keyboardShortcut("n", modifiers: [.command, .shift])
            }
        }

        MenuBarExtra("Luodong Wallpaper", systemImage: "photo.on.rectangle.angled") {
            MenuBarView()
                .environmentObject(container.gallery)
                .environmentObject(container.settings)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
                .environmentObject(container)
                .environmentObject(container.gallery)
                .environmentObject(container.settings)
                .environmentObject(container.loginItem)
                .frame(width: 480)
        }
    }
}
