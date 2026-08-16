import AppKit
import SwiftUI

@MainActor
final class ApplicationDelegate: NSObject, NSApplicationDelegate {
  func applicationDidFinishLaunching(_ notification: Notification) {
    let shouldShowSettings = CommandLine.arguments.contains("--show-settings")
      || !PermanentStorage.hasCompletedOnboarding

    guard shouldShowSettings else {
      return
    }

    PermanentStorage.hasCompletedOnboarding = true
    DispatchQueue.main.async {
      PreferencesWindowController.shared.show(model: .shared)
    }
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
