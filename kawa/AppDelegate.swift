import AppKit

@main
@MainActor
final class ApplicationDelegate: NSObject, NSApplicationDelegate {
  private var statusBar: StatusBarController?

  static func main() {
    let app = NSApplication.shared
    let delegate = ApplicationDelegate()
    app.delegate = delegate
    withExtendedLifetime(delegate) {
      app.run()
    }
  }

  func applicationDidFinishLaunching(_ notification: Notification) {
    let shouldShowSettings = LaunchPresentation.opensSettings(
      for: NSAppleEventManager.shared().currentAppleEvent
    )
    let model = InputSourceManager.shared
    statusBar = StatusBarController(model: model)

    if shouldShowSettings {
      DispatchQueue.main.async {
        PreferencesWindowController.shared.show(model: model)
      }
    }
  }

  func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
    PreferencesWindowController.shared.show(model: .shared)
    return false
  }

  func applicationDidChangeScreenParameters(_ notification: Notification) {
    PreferencesWindowController.shared.screenLayoutDidChange()
  }
}
