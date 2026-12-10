import AppKit
import Carbon
import Combine
import KeyboardShortcuts
import ServiceManagement

struct InputSource: Identifiable, Equatable {
  let tisInputSource: TISInputSource
  let id: String
  let name: String
  let languages: [String]
  let icon: NSImage?
  let menuBarBadge: InputSourceBadge

  init?(tisInputSource: TISInputSource) {
    guard
      let id = tisInputSource.kawaIdentifier,
      let name = tisInputSource.kawaLocalizedName
    else {
      return nil
    }

    self.tisInputSource = tisInputSource
    self.id = id
    self.name = name
    self.languages = tisInputSource.kawaLanguages
    self.icon = Self.loadIcon(from: tisInputSource.kawaIconURL)
    self.menuBarBadge = InputSourceBadge(name: name, primaryLanguage: languages.first)
  }

  var shortcutName: KeyboardShortcuts.Name {
    .init("input-source.\(id)")
  }

  var languageSummary: String {
    guard let primaryLanguage = languages.first else {
      return ""
    }

    return Locale.current.localizedString(forLanguageCode: primaryLanguage) ?? primaryLanguage
  }

  static func == (lhs: InputSource, rhs: InputSource) -> Bool {
    lhs.id == rhs.id
  }

  private static func loadIcon(from url: URL?) -> NSImage? {
    guard let url else {
      return nil
    }

    let candidates = [url.retinaVariant, url.tiffVariant, url]
    return candidates.lazy.compactMap(NSImage.init(contentsOf:)).first
  }
}

@MainActor
final class InputSourceManager: ObservableObject {
  static let shared = InputSourceManager()

  @Published private(set) var sources: [InputSource] = []
  @Published private(set) var selectedSourceID: String?
  @Published private(set) var launchesAtLogin = false
  @Published private(set) var errorMessage: String?
  @Published var menuBarIconMode = PermanentStorage.menuBarIconMode {
    didSet {
      PermanentStorage.menuBarIconMode = menuBarIconMode
    }
  }
  @Published var showsSwitchHUD: Bool {
    didSet {
      PermanentStorage.showsSwitchHUD = showsSwitchHUD
    }
  }
  @Published var interfaceLanguage: InterfaceLanguage {
    didSet {
      PermanentStorage.interfaceLanguage = interfaceLanguage
      text = InterfaceText(interfaceLanguage)
    }
  }

  private(set) var text: InterfaceText

  private var notificationObservers: [NSObjectProtocol] = []

  init() {
    let language = PermanentStorage.interfaceLanguage
    interfaceLanguage = language
    text = InterfaceText(language)
    showsSwitchHUD = PermanentStorage.showsSwitchHUD
    launchesAtLogin = SMAppService.mainApp.status == .enabled
    refreshSources()
    observeInputSourceChanges()
  }

  var hasConfiguredShortcuts: Bool {
    sources.contains { KeyboardShortcuts.getShortcut(for: $0.shortcutName) != nil }
  }

  func refreshSources() {
    guard let inputSourceList = TISCreateInputSourceList(nil, false)?
      .takeRetainedValue() as? [TISInputSource]
    else {
      return
    }

    sources = inputSourceList
      .filter {
        $0.kawaCategory == (kTISCategoryKeyboardInputSource as String) && $0.kawaIsSelectable
      }
      .compactMap(InputSource.init(tisInputSource:))
      .sorted {
        $0.name.localizedStandardCompare($1.name) == .orderedAscending
      }

    refreshSelection()
    bindKeyboardShortcuts()
  }

  func select(_ source: InputSource) {
    let result = TISSelectInputSource(source.tisInputSource)
    guard result == noErr else {
      let message = String(format: text("Could not switch to “%@” (error %d)."), source.name, result)
      // 设置窗口未打开时（例如通过全局快捷键触发），alert 不可见，直接弹出系统对话框。
      if PreferencesWindowController.shared.window?.isVisible == true {
        errorMessage = message
      } else {
        clearError()
        presentErrorAlert(message)
      }
      return
    }

    selectedSourceID = source.id
    if showsSwitchHUD {
      InputSourceHUD.shared.show(source: source)
    }

    DispatchQueue.main.async { [weak self] in
      self?.refreshSelection()
    }
  }

  func setLaunchesAtLogin(_ enabled: Bool) {
    let service = SMAppService.mainApp

    do {
      if enabled {
        try service.register()
      } else if service.status == .enabled || service.status == .requiresApproval {
        // 对未注册的服务调用 unregister 会抛错，先检查状态。
        try service.unregister()
      }

      launchesAtLogin = service.status == .enabled
      if enabled, service.status == .requiresApproval {
        errorMessage = text("Allow Kawa under System Settings → General → Login Items.")
      }
    } catch {
      launchesAtLogin = service.status == .enabled
      errorMessage = error.localizedDescription
    }
  }

  func clearError() {
    errorMessage = nil
  }

  private func presentErrorAlert(_ message: String) {
    let alert = NSAlert()
    alert.alertStyle = .warning
    alert.messageText = text("Could Not Complete the Action")
    alert.informativeText = message
    alert.addButton(withTitle: text("OK"))
    NSApp.activate(ignoringOtherApps: true)
    alert.runModal()
  }

  private func refreshSelection() {
    guard let current = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue() else {
      selectedSourceID = nil
      return
    }

    selectedSourceID = current.kawaIdentifier
  }

  private func bindKeyboardShortcuts() {
    KeyboardShortcuts.removeAllHandlers()

    for source in sources {
      let sourceID = source.id
      KeyboardShortcuts.onKeyUp(for: source.shortcutName) { [weak self] in
        guard
          let self,
          let latestSource = self.sources.first(where: { $0.id == sourceID })
        else {
          return
        }

        self.select(latestSource)
      }
    }
  }

  private func observeInputSourceChanges() {
    let center = DistributedNotificationCenter.default()
    let selectionName = Notification.Name(kTISNotifySelectedKeyboardInputSourceChanged as String)
    let enabledSourcesName = Notification.Name(kTISNotifyEnabledKeyboardInputSourcesChanged as String)

    notificationObservers.append(
      center.addObserver(forName: selectionName, object: nil, queue: .main) { [weak self] _ in
        MainActor.assumeIsolated {
          self?.refreshSelection()
        }
      }
    )

    notificationObservers.append(
      center.addObserver(forName: enabledSourcesName, object: nil, queue: .main) { [weak self] _ in
        MainActor.assumeIsolated {
          self?.refreshSources()
        }
      }
    )
  }
}

private extension URL {
  var retinaVariant: URL {
    let baseName = deletingPathExtension().lastPathComponent
    let directory = deletingLastPathComponent()
    var result = directory.appendingPathComponent("\(baseName)@2x")
    if !pathExtension.isEmpty {
      result.appendPathExtension(pathExtension)
    }
    return result
  }

  var tiffVariant: URL {
    deletingPathExtension().appendingPathExtension("tiff")
  }
}
