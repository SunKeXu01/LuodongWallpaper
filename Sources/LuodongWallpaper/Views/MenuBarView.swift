import AppKit
import SwiftUI

struct MenuBarView: View {
    @Environment(\.openWindow) private var openWindow
    @EnvironmentObject private var viewModel: GalleryViewModel
    @EnvironmentObject private var settings: SettingsStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Luodong Wallpaper")
                .font(.headline)

            Button {
                Task { await viewModel.applyRandomWallpaper() }
            } label: {
                Label("随机更换壁纸", systemImage: "shuffle")
            }
            .buttonStyle(.borderedProminent)

            Toggle("自动更换", isOn: $settings.autoRotateEnabled)
                .onChange(of: settings.autoRotateEnabled) { _ in
                    viewModel.configureAutoRotation()
                }

            if let nextDate = viewModel.nextAutoRotationDate,
               settings.autoRotateEnabled {
                HStack {
                    Text("下次更换")
                    Spacer()
                    Text(nextDate, style: .relative)
                        .foregroundStyle(.secondary)
                }
                .font(.caption)
            }

            Divider()

            Button("打开主窗口") {
                openWindow(id: "main")
                NSApp.activate(ignoringOtherApps: true)
            }

            Button("退出 Luodong Wallpaper") {
                NSApp.terminate(nil)
            }
        }
        .padding()
        .frame(width: 230)
    }
}
