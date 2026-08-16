![Kawa](resource/png/logo.png)

# Kawa NG

[![CI](https://github.com/Akelio-zhang/kawa-ng/actions/workflows/ci.yml/badge.svg)](https://github.com/Akelio-zhang/kawa-ng/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/github/license/Akelio-zhang/kawa-ng)](LICENSE)
[![GitHub Release](https://img.shields.io/github/v/release/Akelio-zhang/kawa-ng?display_name=tag&sort=semver)](https://github.com/Akelio-zhang/kawa-ng/releases)

Kawa NG 是一个驻留在 macOS 菜单栏的输入法快速切换工具。它可以为中文、英文、日文等已启用的输入法分别设置全局快捷键，并支持从菜单中直接切换输入法。

当前版本为 **2.0.0**，由原 Kawa 项目现代化改造而来，面向 Apple Silicon 和较新的 macOS 开发环境。

## 下载

[**直接下载最新版 Kawa（Apple Silicon）**](https://github.com/Akelio-zhang/kawa-ng/releases/latest/download/Kawa-arm64.zip)

该固定链接会在首个 Release 发布完成后生效。也可以前往 [GitHub Releases](https://github.com/Akelio-zhang/kawa-ng/releases) 查看历史版本及对应的 SHA-256 校验文件。

下载后解压 `Kawa-arm64.zip`，将 `Kawa.app` 移入“应用程序”目录并打开。当前自动发布包使用 ad-hoc 签名，尚未接入 Apple Developer ID 签名和公证。如果 macOS 阻止首次打开，请先尝试打开一次，然后前往“系统设置 → 隐私与安全性”，确认应用来源可信后选择“仍要打开”。详见 [Apple 官方说明](https://support.apple.com/guide/mac-help/mh40617/mac)。

## 系统要求

- Apple Silicon Mac（当前仅构建 `arm64`）
- macOS 14 或更高版本
- Xcode 16 或更高版本（本地已使用 Xcode 26.6 验证）
- 首次构建需要联网解析 Swift Package Manager 依赖

## 当前功能

- 为每个已启用输入法设置独立的全局快捷键
- 从菜单栏查看并直接切换输入法
- 菜单栏始终显示固定的 Kawa 图标，不随输入法切换而变化
- 可选的居中切换提示，不抢占当前应用的键盘焦点
- 支持登录时启动
- 输入法列表变化后自动刷新，也可以手动刷新
- 无需辅助功能或输入监控权限

## 技术变化

- 使用 Swift 6，并启用严格并发检查
- 使用 SwiftUI 构建菜单栏、设置窗口和切换提示
- 保留 AppKit 和 Carbon 输入源接口以完成系统输入法切换
- 使用 Swift Package Manager 管理 `KeyboardShortcuts 3.0.1`
- 移除 Carthage、MASShortcut、Storyboard 和旧版 Intel 构建配置

## 本地构建与运行

### 使用 Xcode

1. 使用 Xcode 打开 `kawa.xcodeproj`。
2. 选择 `kawa` scheme 和本机运行目标 `My Mac`。
3. 点击 Run，或按 `Command-R`。

Kawa 是菜单栏应用，不会显示在 Dock 中。首次运行会自动打开设置窗口；之后可以点击菜单栏中的 Kawa 图标并选择“设置…”。

### 使用命令行

在仓库根目录执行：

```bash
xcodebuild -quiet \
  -project kawa.xcodeproj \
  -scheme kawa \
  -configuration Debug \
  -sdk macosx \
  -arch arm64 \
  -derivedDataPath "$PWD/build/DerivedData" \
  CODE_SIGNING_ALLOWED=NO \
  build
```

构建后的应用位于：

```text
build/DerivedData/Build/Products/Debug/Kawa.app
```

启动刚刚构建的应用：

```bash
open "$PWD/build/DerivedData/Build/Products/Debug/Kawa.app"
```

如果 Kawa 已经运行，`open` 会继续使用原有进程。修改代码并重新构建后，可以先退出旧进程，再启动新版本：

```bash
pkill -x Kawa 2>/dev/null || true
open "$PWD/build/DerivedData/Build/Products/Debug/Kawa.app"
```

需要强制显示设置窗口进行调试时，可以执行：

```bash
pkill -x Kawa 2>/dev/null || true
open -n "$PWD/build/DerivedData/Build/Products/Debug/Kawa.app" \
  --args --show-settings
```

以上命令会跳过代码签名，仅适用于本地开发和运行，不会生成可分发的安装包。

## CI 与发布

- [CI 工作流](.github/workflows/ci.yml)会在分支推送、Pull Request 和手动触发时，使用 GitHub 的 Apple Silicon macOS runner 构建 Debug 版本。
- [Release 工作流](.github/workflows/release.yml)会在推送 `v*` 标签时构建 Release 版本，执行 ad-hoc 签名，并发布 `Kawa-arm64.zip` 和 `Kawa-arm64.zip.sha256`。
- 标签中的版本号必须与 `kawa/Info.plist` 的 `CFBundleShortVersionString` 一致，否则发布任务会停止。

发布 2.0.0 的示例：

```bash
git tag v2.0.0
git push origin v2.0.0
```

标签推送成功后，可以在仓库的 Actions 页面查看构建进度。工作流完成后，Release badge、Releases 页面和上方的直接下载链接会自动指向最新版本。

## 使用方式

1. 打开 Kawa 设置窗口，在“快捷键”页面为常用输入法录制快捷键。
2. 保持其他应用位于前台，按对应快捷键即可直接切换输入法。
3. 在“通用”页面可以控制登录时启动和输入法切换提示。
4. 也可以点击菜单栏 Kawa 图标，从输入法列表中直接切换。

## License

Kawa NG 基于[原 Kawa 项目](https://github.com/utatti/kawa)继续开发，并依照 [MIT License](LICENSE) 发布。
