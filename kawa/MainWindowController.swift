import AppKit
import SwiftUI

@MainActor
final class PreferencesWindowController: NSWindowController, NSWindowDelegate {
  static let shared = PreferencesWindowController()

  private init() {
    super.init(window: nil)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  func show(model: InputSourceManager) {
    if window == nil {
      let window = NSWindow(
        contentRect: NSRect(x: 0, y: 0, width: 560, height: 420),
        styleMask: [.titled, .closable, .miniaturizable],
        backing: .buffered,
        defer: false
      )
      window.title = model.text("Kawa — Settings")
      window.isReleasedWhenClosed = false
      // 偏好设置式工具栏：标签项图标 + 文字居中展示。
      window.toolbarStyle = .preference
      window.delegate = self
      window.contentViewController = NSHostingController(rootView: PreferencesView(model: model))
      window.center()
      self.window = window
    }

    showWindow(nil)
    window?.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
  }
}

@MainActor
final class InputSourceHUD {
  static let shared = InputSourceHUD()

  private var panel: NSPanel?
  private var hideWorkItem: DispatchWorkItem?

  private init() {}

  func show(source: InputSource) {
    hideWorkItem?.cancel()

    let panel = makePanel(source: source)
    self.panel?.orderOut(nil)
    self.panel = panel

    position(panel)
    panel.alphaValue = 0
    panel.orderFrontRegardless()

    let reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    if reduceMotion {
      panel.alphaValue = 1
    } else {
      NSAnimationContext.runAnimationGroup { context in
        context.duration = 0.12
        context.timingFunction = CAMediaTimingFunction(name: .easeOut)
        panel.animator().alphaValue = 1
      }
    }

    let workItem = DispatchWorkItem { [weak self, weak panel] in
      guard let self, let panel else {
        return
      }

      self.hide(panel, reduceMotion: reduceMotion)
    }
    hideWorkItem = workItem
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.9, execute: workItem)
  }

  private func makePanel(source: InputSource) -> NSPanel {
    let panel = NSPanel(
      contentRect: NSRect(x: 0, y: 0, width: 190, height: 92),
      styleMask: [.borderless, .nonactivatingPanel],
      backing: .buffered,
      defer: false
    )

    panel.backgroundColor = .clear
    panel.isOpaque = false
    panel.hasShadow = true
    panel.level = .statusBar
    panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
    panel.hidesOnDeactivate = false
    panel.isMovable = false
    panel.contentView = NSHostingView(rootView: InputSourceHUDView(source: source))
    return panel
  }

  private func position(_ panel: NSPanel) {
    let pointer = NSEvent.mouseLocation
    let screen = NSScreen.screens.first { NSMouseInRect(pointer, $0.frame, false) } ?? NSScreen.main
    guard let visibleFrame = screen?.visibleFrame else {
      return
    }

    let origin = NSPoint(
      x: visibleFrame.midX - panel.frame.width / 2,
      y: visibleFrame.midY - panel.frame.height / 2
    )
    panel.setFrameOrigin(origin)
  }

  private func hide(_ panel: NSPanel, reduceMotion: Bool) {
    guard self.panel === panel else {
      return
    }

    if reduceMotion {
      panel.orderOut(nil)
      self.panel = nil
      return
    }

    NSAnimationContext.runAnimationGroup { context in
      context.duration = 0.16
      context.timingFunction = CAMediaTimingFunction(name: .easeIn)
      panel.animator().alphaValue = 0
    } completionHandler: { [weak self, weak panel] in
      MainActor.assumeIsolated {
        panel?.orderOut(nil)
        if self?.panel === panel {
          self?.panel = nil
        }
      }
    }
  }
}

private struct InputSourceHUDView: View {
  let source: InputSource

  var body: some View {
    HStack(spacing: 14) {
      InputSourceIcon(source: source, size: 38)

      Text(source.name)
        .font(.system(size: 17, weight: .semibold))
        .lineLimit(2)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .padding(.horizontal, 18)
    .frame(width: 190, height: 92)
    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    .overlay {
      RoundedRectangle(cornerRadius: 18, style: .continuous)
        .strokeBorder(.white.opacity(0.16))
    }
  }
}
