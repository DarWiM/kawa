![Kawa logo](resource/png/logo.png)

# Kawa

[![Apple Silicon build status](https://github.com/DarWiM/kawa/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/DarWiM/kawa/actions/workflows/ci.yml?query=branch%3Amaster)

Switch macOS input sources with shortcuts on Apple Silicon. Assign a shortcut to each keyboard layout or input method and switch to it directly.

**[Download Kawa for Apple Silicon](https://github.com/DarWiM/kawa/releases/latest/download/Kawa-arm64.zip)** · [Release notes](https://github.com/DarWiM/kawa/releases/latest) · [Screenshots](#screenshots)

Requires **macOS 14 or later**, including **macOS 26 (Tahoe)** and **macOS 27 (Golden Gate)**. No Xcode or Rosetta needed. macOS may ask you to approve the app on first launch; see [installation instructions](#install).

This Apple Silicon fork is based on [Akelio-zhang/kawa-ng 2.1.0](https://github.com/Akelio-zhang/kawa-ng/tree/v2.1.0), which continues [Hyunje Jun's original Kawa](https://github.com/hatashiro/kawa).

See [CHANGELOG.md](CHANGELOG.md) for what changed here and the releases inherited from upstream.

## Install

Download `Kawa-arm64.zip` using the link above, extract it, and move `Kawa.app` to Applications. The [SHA-256 checksum](https://github.com/DarWiM/kawa/releases/latest/download/Kawa-arm64.zip.sha256) is available separately.

Release builds are ad hoc signed, **not Developer ID signed or notarized**. If macOS blocks the first launch, check that the download came from this repository. If you choose to trust it, follow [Apple's instructions to approve this app](https://support.apple.com/guide/mac-help/mh40617/mac) in **System Settings → Privacy & Security → Open Anyway** after attempting to open it.

If the original Kawa is already installed, avoid replacing it by accident. Quit it before trying the fork if both use the same keyboard shortcuts.

## What this fork adds

| Feature | Behavior |
| --- | --- |
| Interface language | English, Russian, and Simplified Chinese. **General** lists the languages and links to macOS **System Settings → General → Language & Region → Applications**. Set Kawa’s language there, then reopen Kawa. |
| Menu bar display | Choose a preview in **General**: the Kawa icon, the current input source as a label such as **EN** or **RU**, or no item. When several layouts use the same language, or a language code is unavailable, the label shows the layout name instead. |
| Hiding the menu bar item | Choose **Hidden** in **General**, or hold `⌘` and drag the item out of the menu bar. Both save the hidden state. Kawa and its shortcuts keep running. |
| Opening settings | Open the app from Finder or Spotlight to show settings, including when it is already running or the menu bar item is hidden. Starting at login is silent. |
| Settings window | Native macOS toolbar tabs, fixed width, and height fitted to the active tab. Drag the labeled strip at the bottom to set the saved maximum height. The window may shrink back to fit a short tab after the drag; long contents scroll. A smaller display limits the window without replacing the saved maximum. |
| Quitting | The button at the bottom of either settings tab quits Kawa, even when its menu bar item is hidden. The standard window close button only closes settings. |
| Shortcut recording | [KeyboardShortcuts 3.1.0](https://github.com/sindresorhus/KeyboardShortcuts/releases/tag/3.1.0) includes the [recorder compatibility fix for macOS 26/27](https://github.com/sindresorhus/KeyboardShortcuts/issues/241). Use combinations such as `⌃1` if they are not already in use. |

Kawa still supports direct input-source selection from its menu, an optional centered switching indicator that does not take keyboard focus, and automatic or manual refresh of the input-source list. It does not ask for Accessibility or Input Monitoring permissions.

## Screenshots

| Shortcuts | General |
| --- | --- |
| ![Shortcuts settings in light appearance](resource/png/screenshots/shortcuts-light.png) | ![General settings in light appearance](resource/png/screenshots/general-light.png) |

<details>
<summary>Dark appearance</summary>

| Shortcuts | General |
| --- | --- |
| ![Shortcuts settings in dark appearance](resource/png/screenshots/shortcuts-dark.png) | ![General settings in dark appearance](resource/png/screenshots/general-dark.png) |

</details>

## Use

1. Open **Kawa**. Go to **Shortcuts**, click the field beside an enabled input source, and press the desired combination once recording starts.
2. Press the shortcut from another app, or select the input source directly from Kawa's menu.
3. Use **General** to open macOS language settings, choose what the menu bar shows, or enable **Launch at Login** and the switching indicator.
4. If the item is hidden, reopen **Kawa** to change its settings or quit it.

This fork keeps its settings separate from the original Kawa and kawa-ng. It does not import their shortcuts. Quit the previous build before trying another copy.

## Caveats

Some Chinese, Japanese, Korean, and Vietnamese input methods may not take effect immediately in the active text field, even when macOS shows the new input source. This fork does not add a workaround for the [CJKV limitation documented by the original Kawa project](https://github.com/hatashiro/kawa#cjkv-input-sources).

## Build from source

- Apple Silicon (`arm64`) and macOS **14 or later**.
- **Xcode 26 or later** (checked with Xcode 26.5).
- Internet access the first time Xcode resolves the Swift package dependency.

Open `kawa.xcodeproj`, choose the **kawa** scheme and **My Mac**, then build and run. For a terminal build from the repository root:

```sh
xcodebuild \
  -project kawa.xcodeproj \
  -scheme kawa \
  -configuration Release \
  -sdk macosx \
  -arch arm64 \
  -derivedDataPath "$PWD/build/Local" \
  -disableAutomaticPackageResolution \
  build
```

Open `build/Local/Build/Products/Release/Kawa.app`. The [CI workflow](.github/workflows/ci.yml) checks Debug builds. The [release workflow](.github/workflows/release.yml) builds, verifies, and publishes an Apple Silicon prerelease when a `v` tag matches the app version and its changelog entry.

## Sources and credits

| Source | Contribution |
| --- | --- |
| [Kawa by Hyunje Jun](https://github.com/hatashiro/kawa) | The original input-source switcher and the MIT-licensed code inherited through kawa-ng. |
| [Akelio-zhang/kawa-ng 2.1.0, commit `06fcbd9`](https://github.com/Akelio-zhang/kawa-ng/commit/06fcbd931a16e734a888ea06b5db40cffd7ffef7) | The direct code base: Apple Silicon support, SwiftUI settings, input switching, global shortcuts, and the switching indicator. |
| [KeyboardShortcuts 3.1.0 by Sindre Sorhus and contributors](https://github.com/sindresorhus/KeyboardShortcuts/releases/tag/3.1.0) | The Swift package for recording and registering global shortcuts. The [macOS 26/27 recorder fix](https://github.com/sindresorhus/KeyboardShortcuts/commit/df7b7ce53a2cfa4434513411f24972dd5ae0b50d), reported in [#241](https://github.com/sindresorhus/KeyboardShortcuts/issues/241), comes from that release. |
| [This fork](CHANGELOG.md#220--this-fork) | Localization, text input-source labels, hiding and restoring the menu bar item, opening settings on demand, adaptive window height, and quitting from settings were implemented on top of kawa-ng. |

The following forks were evaluated but not merged: [bencasper's universal build](https://github.com/hatashiro/kawa/pull/37), [synthdnb's SwiftPM migration](https://github.com/synthdnb/kawa/commit/a6e8c2a), [real-michael-zhou's launch and hotkey changes](https://github.com/real-michael-zhou/kawa/commit/0ad7231), and [edwardez's CJKV workaround](https://github.com/edwardez/kawa/releases/tag/v2.0.0). [Kawa Modern](https://github.com/ghotriw/kawa-modern) was a visual reference, not a code source.

Native integration references: Apple's [macOS settings guidelines](https://developer.apple.com/design/human-interface-guidelines/settings), [menu bar item visibility](https://developer.apple.com/documentation/appkit/nsstatusitem/isvisible), and [launch event constants](https://developer.apple.com/documentation/coreservices/apple_events/1556410-launch_apple_event_constants). The [EXO](https://github.com/exo-explore/exo/blob/main/app/EXO/EXO/Models/AppLaunchKind.swift) and [Conduit](https://github.com/cogwheel0/conduit/blob/main/desktop/crates/app/src/shell/login_item.rs) login-item implementations served as references.

## License

[MIT](LICENSE). The original copyright notice is retained. Thanks to the maintainers and contributors of [Kawa](https://github.com/hatashiro/kawa), [kawa-ng](https://github.com/Akelio-zhang/kawa-ng), and [KeyboardShortcuts](https://github.com/sindresorhus/KeyboardShortcuts).
