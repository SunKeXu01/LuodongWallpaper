import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var container: AppContainer
    @EnvironmentObject private var viewModel: GalleryViewModel
    @EnvironmentObject private var settings: SettingsStore
    @EnvironmentObject private var loginItem: LoginItemManager
    @State private var cacheSize = "计算中…"
    @State private var cacheMessage: String?

    var body: some View {
        Form {
            Section("壁纸") {
                Toggle("应用到全部显示器", isOn: $settings.applyToAllScreens)
                Toggle("自动更换壁纸", isOn: $settings.autoRotateEnabled)
                    .onChange(of: settings.autoRotateEnabled) { _ in
                        viewModel.configureAutoRotation()
                    }

                Picker("更换周期", selection: $settings.autoRotateHours) {
                    ForEach(SettingsStore.rotationIntervals) { option in
                        Text(option.title).tag(option.hours)
                    }
                }
                .disabled(!settings.autoRotateEnabled)
                .onChange(of: settings.autoRotateHours) { _ in
                    viewModel.configureAutoRotation()
                }

                if let nextDate = viewModel.nextAutoRotationDate,
                   settings.autoRotateEnabled {
                    LabeledContent("下次更换") {
                        Text(nextDate, style: .time)
                            .monospacedDigit()
                    }
                }
            }

            Section("后台运行") {
                Toggle(
                    "登录后自动运行",
                    isOn: Binding(
                        get: { loginItem.isEnabled },
                        set: { loginItem.setEnabled($0) }
                    )
                )

                Text("关闭主窗口后，菜单栏和自动换图仍会继续工作；选择“退出 Luodong Wallpaper”会完全结束应用。")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if loginItem.requiresApproval {
                    HStack {
                        Text("需要在系统设置中允许登录项。")
                            .font(.caption)
                            .foregroundStyle(.orange)
                        Spacer()
                        Button("打开系统设置") {
                            loginItem.openSystemSettings()
                        }
                    }
                }

                if let errorMessage = loginItem.errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }

            Section("缓存") {
                LabeledContent("原图缓存", value: cacheSize)
                Button("清空原图缓存") {
                    Task {
                        do {
                            try await container.cache.clear()
                            cacheMessage = "缓存已清空"
                            await refreshCacheSize()
                        } catch {
                            cacheMessage = error.localizedDescription
                        }
                    }
                }
                if let cacheMessage {
                    Text(cacheMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            Section("拾光接口") {
                TextField("Timeline-Client", text: $settings.timelineClientKey)
                LabeledContent("设备 ID", value: settings.timelineDeviceID)
                    .textSelection(.enabled)
                Text("默认值是接口文档公开的测试 Key，可能随时停用。正式发布前请向拾光作者申请授权并在这里替换。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("关于") {
                LabeledContent("版本", value: "0.1.0 MVP")
                Link("数据来自 Wallhaven", destination: URL(string: "https://wallhaven.cc")!)
                Link("拾光壁纸接口文档", destination: URL(string: "https://doc.timeline.ink/#/api-image")!)
                Text("图片版权归原作者所有。应用仅提供个人桌面壁纸浏览与设置能力。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .padding(.vertical)
        .task {
            await refreshCacheSize()
        }
    }

    private func refreshCacheSize() async {
        do {
            let bytes = try await container.cache.cacheSize()
            cacheSize = ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
        } catch {
            cacheSize = "无法读取"
        }
    }
}
