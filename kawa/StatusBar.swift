import AppKit
import Combine
import SwiftUI

@MainActor
final class StatusBarController {
  private let model: InputSourceManager
  private let statusItem: NSStatusItem
  private let menuController: StatusMenuController
  private let kawaIcon = NSImage(named: "StatusItemIcon")
  private var stateObservation: AnyCancellable?
  private var visibilityObservation: NSKeyValueObservation?
  private var settingVisibility = false

  init(model: InputSourceManager) {
    self.model = model
    menuController = StatusMenuController(model: model)
    statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    statusItem.behavior = [.removalAllowed]
    statusItem.menu = menuController.menu
    statusItem.button?.imageScaling = .scaleProportionallyDown
    kawaIcon?.isTemplate = true

    visibilityObservation = statusItem.observe(\.isVisible, options: [.new]) { [weak self] _, change in
      guard change.newValue == false else { return }
      MainActor.assumeIsolated {
        guard let self, !self.settingVisibility, self.model.menuBarIconMode != .hidden else { return }
        self.model.menuBarIconMode = .hidden
      }
    }

    stateObservation = model.$menuBarIconMode
      .combineLatest(model.$selectedSourceID.removeDuplicates(), model.$sources)
      .sink { [weak self] mode, selection, sources in
        self?.apply(mode, selection: selection, sources: sources)
      }
  }

  private func apply(_ mode: MenuBarIconMode, selection: String?, sources: [InputSource]) {
    if mode != .hidden, let button = statusItem.button {
      if mode == .inputSource, let source = sources.first(where: { $0.id == selection }) {
        let alternatives = sources.lazy.filter { $0.id != source.id }.map(\.menuBarBadge)
        button.image = nil
        button.title = source.menuBarBadge.title(among: alternatives)
        button.toolTip = source.name
        button.setAccessibilityLabel("Kawa: \(source.name)")
        statusItem.length = NSStatusItem.variableLength
      } else {
        button.title = ""
        button.image = kawaIcon
        button.toolTip = "Kawa"
        button.setAccessibilityLabel("Kawa")
        statusItem.length = NSStatusItem.squareLength
      }
    }

    let visible = mode != .hidden
    if statusItem.isVisible != visible {
      settingVisibility = true
      statusItem.isVisible = visible
      settingVisibility = false
    }
  }
}

struct InputSourceIcon: View {
  let source: InputSource?
  let size: CGFloat

  var body: some View {
    Group {
      if let icon = source?.icon {
        Image(nsImage: icon)
          .resizable()
          .scaledToFit()
      } else {
        Image(systemName: "keyboard")
          .resizable()
          .scaledToFit()
          .symbolRenderingMode(.hierarchical)
      }
    }
    .frame(width: size, height: size)
    .accessibilityHidden(true)
  }
}
