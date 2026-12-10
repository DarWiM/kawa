import AppKit
import SwiftUI

@MainActor
final class ApplicationDelegate: NSObject, NSApplicationDelegate {
  func applicationDidFinishLaunching(_ notification: Notification) {
    guard LaunchPresentation.opensSettings(for: NSAppleEventManager.shared().currentAppleEvent) else {
      return
    }

    DispatchQueue.main.async {
      PreferencesWindowController.shared.show(model: .shared)
    }
  }

  func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
    PreferencesWindowController.shared.show(model: .shared)
    return false
  }
}

@main
struct KawaApp: App {
  @NSApplicationDelegateAdaptor(ApplicationDelegate.self) private var applicationDelegate
  @StateObject private var inputSources = InputSourceManager.shared

  var body: some Scene {
    MenuBarExtra {
      MenuBarContentView(model: inputSources)
    } label: {
      MenuBarLabel()
    }
    .menuBarExtraStyle(.menu)
  }
}
