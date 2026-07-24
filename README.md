# LuodongWallpaper

一款面向 macOS 的原生静态壁纸应用。当前 MVP 支持 Wallhaven 与拾光壁纸接口，默认只展示 SFW 内容。

## 当前功能

- Wallhaven SFW 图库
- 拾光周度精选、故纸堆、每日摄影、必应、Windows 聚焦、NASA 与故宫图源
- 关键词、分类、排序、比例和最低分辨率筛选
- 自适应缩略图网格与原图预览
- 本地收藏
- 最近使用壁纸历史
- 原图下载
- 设置当前显示器或全部显示器壁纸
- 菜单栏随机换图
- 应用运行期间定时自动换图
- 登录后自动运行
- 2 GB 原图缓存上限与自动清理

## 下载与首次启动

请从 [GitHub Releases](https://github.com/SunKeXu01/LuodongWallpaper/releases) 下载最新版本，解压后将 `LuodongWallpaper.app` 移动到“应用程序”文件夹。

当前发布版本尚未经过 Apple 公证，首次启动时可能会被 Gatekeeper 拦截。请按以下步骤打开：

1. 在“Apple 无法验证 LuodongWallpaper”的提示中点击“完成”。
2. 打开“系统设置” →“隐私与安全性”。
3. 滚动到“安全性”，找到 LuodongWallpaper。
4. 点击“仍要打开”，输入密码并确认。

## 开发环境

- macOS 13 或更高版本
- Swift 6
- 完整版 Xcode（推荐）

当前工程也可以通过 Swift Package Manager 编译：

```bash
swift build
swift run LuodongWallpaper
```

完整 Xcode 安装后，可以使用 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 根据 `project.yml` 生成正式的 `.xcodeproj`：

```bash
xcodegen generate
open LuodongWallpaper.xcodeproj
```

单元测试使用 XCTest，需要完整 Xcode 提供的 macOS 测试运行时：

```bash
swift test
```

可在不启动图形界面的情况下验证拾光接口：

```bash
swiftc \
  Sources/LuodongWallpaper/Models/Wallpaper.swift \
  Sources/LuodongWallpaper/Models/SearchOptions.swift \
  Sources/LuodongWallpaper/Services/WallpaperProvider.swift \
  Sources/LuodongWallpaper/Services/TimelineURLDecryptor.swift \
  Sources/LuodongWallpaper/Services/TimelineClient.swift \
  Tools/TimelineProbe.swift \
  -o /tmp/luodong-timeline-probe
/tmp/luodong-timeline-probe
```

## 数据与版权

图库数据来自 [Wallhaven API](https://wallhaven.cc/help/api) 与[拾光图片接口](https://doc.timeline.ink/#/api-image)。图片版权归各自原作者所有。本项目不镜像或重新分发图库，只在用户浏览、下载或设置壁纸时按需访问。

拾光接口默认使用其文档公开的测试 Key `6d8l97`，并为每次安装生成一个持久化设备 ID。测试 Key 可能随时停用，正式发布前应向拾光作者申请合作授权。

## 后续计划

- 后台下载失败重试与唤醒恢复
- 缩略图磁盘缓存与容量淘汰策略
- 当前壁纸历史记录
- 多显示器分别选择图源
- Developer ID 签名、公证与安装包
