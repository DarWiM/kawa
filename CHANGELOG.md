# Changelog

## 2.2.1 — this fork

- Use the language selected for Kawa in macOS Language & Region for the interface, shortcut recorder, and input-source labels.
- List supported interface languages next to the system settings link and replace the menu bar mode menu with three preview buttons.

## 2.2.0 — this fork

### Added

- Add an in-app language picker for System Default, English, Russian, and Simplified Chinese. Apply the selection immediately and save it for the next launch. Use English when none of the system's preferred languages is supported.
- Use plain Russian terminology for key combinations, appearance, and the app language.
- Add three saved menu bar modes: Kawa icon, current input-source label, and hidden. Show language codes such as `EN` and `RU`, with the input-source name for layouts that share a language or lack a code.
- Let users remove the item by holding `⌘` and dragging it out of the menu bar. Save **Hidden** without quitting Kawa or disabling its shortcuts.
- Add a **Quit Kawa** button to both settings tabs, usable even when the menu bar item is hidden.

### Changed

- Show settings on every manual open, including when the app is already running or its item is hidden. Keep launch at login silent.
- Fit the height to the active settings tab and keep the width fixed. Save the maximum height when the user drags the labeled bottom strip, allow longer content to scroll, and fit on smaller displays without changing the saved limit.
- Ship the fork under the name **Kawa** with its own settings, separate from the original Kawa and upstream kawa-ng.

### Fixed

- Use [KeyboardShortcuts 3.1.0](https://github.com/sindresorhus/KeyboardShortcuts/releases/tag/3.1.0) for the [shortcut recorder fix on macOS 26/27](https://github.com/sindresorhus/KeyboardShortcuts/issues/241).
- Set the settings window width before presenting it so it does not open collapsed.
- Identify the active layout by text even when macOS supplies no per-layout icon, rather than showing the same keyboard icon for different layouts.

## Inherited releases

The entries below are from [kawa-ng](https://github.com/Akelio-zhang/kawa-ng) and [Kawa](https://github.com/hatashiro/kawa).

## 2.1.0 (5 Oct 2026)

* Rename the application to kawa-ng while preserving the bundle identifier and existing preferences.
* Use native toolbar tabs in settings and switch panes without crossfade transitions.
* Show input-source switching errors when settings are closed without repeating dismissed alerts.
* Safely handle unavailable input-source lists and login-item registration states.
* Update CI and release packaging for the renamed application.

## 2.0.0 (16 Aug 2026)

* Add native Apple Silicon support.
* Replace Carthage and MASShortcut with Swift Package Manager and KeyboardShortcuts.
* Rebuild the menu bar and settings experience with SwiftUI.
* Add current-input-source state, direct menu switching, and a lightweight switch HUD.
* Move to Swift 6 and macOS 14.

## 1.1.0 (10 Nov 2017)

* Remove previous notifications on new one (#17)

## 1.0.1 (18 Sep 2017)

* Make statusbar icon visible in dark UI

## 1.0.0 (16 Sep 2017)

* Add an option to show macOS notification on source change (#9)
* Implement a proper workaround for the known CJKV bug (#12)
* Update licenses for 2017
* Minor code refactoring

## 0.1.3 (3 Oct 2016)

* Use Swift 3
* Remove 'advanced input switching'

## 0.1.2 (6 Aug 2015)

* Change 'simple method' option to 'advanced method' option.
* Open 'Preferences' initially only for the first launch.

## 0.1.0 (6 Aug 2015)

* Initial release
