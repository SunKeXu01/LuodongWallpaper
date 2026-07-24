import SwiftUI

struct FilterSidebar: View {
    @EnvironmentObject private var viewModel: GalleryViewModel
    @EnvironmentObject private var settings: SettingsStore

    var body: some View {
        Form {
            Section("图源") {
                Picker("内容来源", selection: $viewModel.providerID) {
                    ForEach(WallpaperProviderID.allCases) { provider in
                        Text(provider.title).tag(provider)
                    }
                }
                .onChange(of: viewModel.providerID) { _ in
                    if viewModel.providerID == .timeline,
                       ![
                           WallpaperSorting.toplist,
                           WallpaperSorting.dateAdded,
                           WallpaperSorting.random
                       ].contains(viewModel.searchOptions.sorting) {
                        viewModel.searchOptions.sorting = .toplist
                    }
                    search()
                }
            }

            if viewModel.providerID == .wallhaven {
                Section("搜索") {
                    TextField("关键词或标签", text: $viewModel.searchOptions.query)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit(search)
                }

                Section("内容") {
                    Picker("分类", selection: $viewModel.searchOptions.category) {
                        ForEach(WallpaperCategory.allCases) { category in
                            Text(category.title).tag(category)
                        }
                    }

                    Picker("排序", selection: $viewModel.searchOptions.sorting) {
                        ForEach(WallpaperSorting.allCases) { sorting in
                            Text(sorting.title).tag(sorting)
                        }
                    }

                    Picker("画面比例", selection: $viewModel.searchOptions.ratio) {
                        ForEach(WallpaperRatio.allCases) { ratio in
                            Text(ratio.title).tag(ratio)
                        }
                    }

                    Picker("最低分辨率", selection: $viewModel.searchOptions.minimumResolution) {
                        Text("1920 × 1080").tag("1920x1080")
                        Text("2560 × 1440").tag("2560x1440")
                        Text("3840 × 2160").tag("3840x2160")
                        Text("5120 × 2880").tag("5120x2880")
                    }
                }
            } else {
                Section("拾光图库") {
                    Picker("图集", selection: $viewModel.searchOptions.timelineFeed) {
                        ForEach(TimelineFeed.allCases) { feed in
                            Text(feed.title).tag(feed)
                        }
                    }

                    Picker("分类", selection: $viewModel.searchOptions.timelineCategory) {
                        ForEach(TimelineCategory.allCases) { category in
                            Text(category.title).tag(category)
                        }
                    }

                    Picker("排序", selection: $viewModel.searchOptions.sorting) {
                        Text("热门").tag(WallpaperSorting.toplist)
                        Text("最新").tag(WallpaperSorting.dateAdded)
                        Text("随机").tag(WallpaperSorting.random)
                    }
                }
            }

            Section {
                Button(action: search) {
                    Label("应用筛选", systemImage: "line.3.horizontal.decrease.circle")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.isLoading)
            }

            Section("自动更换") {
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

                Toggle("全部显示器", isOn: $settings.applyToAllScreens)
                    .disabled(!settings.autoRotateEnabled)

                if let nextDate = viewModel.nextAutoRotationDate,
                   settings.autoRotateEnabled {
                    LabeledContent("下次更换") {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(nextDate, style: .time)
                                .monospacedDigit()
                            Text(nextDate, style: .relative)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                } else {
                    LabeledContent("下次更换", value: "已关闭")
                        .foregroundStyle(.secondary)
                }

                Button {
                    Task { await viewModel.changeWallpaperNow() }
                } label: {
                    Label("立即更换", systemImage: "arrow.triangle.2.circlepath")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }

            Section("内容说明") {
                Label("仅展示 SFW 内容", systemImage: "checkmark.shield")
                    .foregroundStyle(.secondary)
                if viewModel.providerID == .wallhaven {
                    Link("Wallhaven 使用条款", destination: URL(string: "https://wallhaven.cc/terms")!)
                        .font(.caption)
                } else {
                    Link("拾光接口文档", destination: URL(string: "https://doc.timeline.ink/#/api-image")!)
                        .font(.caption)
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Luodong Wallpaper")
    }

    private func search() {
        viewModel.mode = .browse
        Task { await viewModel.loadFirstPage() }
    }
}
