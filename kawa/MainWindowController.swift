import AppKit
import SwiftUI

@MainActor
final class PreferencesWindowController: NSWindowController, NSWindowDelegate {
  static let shared = PreferencesWindowController()

  private var preferredContentHeight: CGFloat?
  private var gripDrag: (frame: NSRect, pointerY: CGFloat)?
  private var resizeScheduled = false

  private init() {
    super.init(window: nil)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  func show(model: InputSourceManager) {
    let isFirstPresentation = window == nil
    if isFirstPresentation {
      let window = NSWindow(
        contentRect: NSRect(x: 0, y: 0, width: PreferencesSizing.width, height: 420),
        styleMask: [.titled, .closable],
        backing: .buffered,
        defer: false
      )
      window.title = model.text("Kawa — Settings")
      window.isReleasedWhenClosed = false
      // 偏好设置式工具栏：标签项图标 + 文字居中展示。
      window.toolbarStyle = .preference
      window.delegate = self
      let host = NSHostingController(rootView: PreferencesView(model: model) { [weak self] height in
        self?.preferredContentHeight = height
        self?.screenLayoutDidChange()
      })
      host.sizingOptions = []
      window.contentViewController = host
      self.window = window
    }

    resizeToContent()
    if isFirstPresentation {
      window?.center()
    }
    showWindow(nil)
    window?.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
  }

  func beginGripDrag(at pointerY: CGFloat) {
    guard let window else { return }
    gripDrag = (window.frame, pointerY)
  }

  func moveGrip(to pointerY: CGFloat) {
    guard let window, let gripDrag, let screen = window.screen else { return }
    let minimumContent = NSRect(x: 0, y: 0, width: PreferencesSizing.width, height: PreferencesSizing.minimumHeight)
    let minimum = window.frameRect(forContentRect: minimumContent).height
    let target = PreferencesSizing.draggedFrame(
      initial: gripDrag.frame,
      delta: gripDrag.pointerY - pointerY,
      minimumFrameHeight: minimum,
      visibleScreen: screen.visibleFrame
    )
    if target != window.frame {
      window.setFrame(target, display: true)
    }
  }

  func endGripDrag() {
    let initialHeight = gripDrag?.frame.height
    gripDrag = nil
    if let window, let initialHeight, window.frame.height != initialHeight {
      PermanentStorage.maximumPreferencesHeight = window.contentRect(forFrameRect: window.frame).height
    }
    screenLayoutDidChange()
  }

  func windowDidChangeScreen(_ notification: Notification) {
    screenLayoutDidChange()
  }

  func screenLayoutDidChange() {
    guard !resizeScheduled else { return }
    resizeScheduled = true
    DispatchQueue.main.async { [weak self] in
      guard let self else { return }
      self.resizeScheduled = false
      self.resizeToContent()
    }
  }

  private func resizeToContent() {
    guard let window, gripDrag == nil, let screen = window.screen ?? NSScreen.main else { return }
    let frame = window.frame
    let contentHeight = window.contentRect(forFrameRect: frame).height
    let chrome = frame.height - contentHeight
    let visible = screen.visibleFrame
    let target = PreferencesSizing.frame(
      current: frame,
      measuredHeight: preferredContentHeight ?? contentHeight,
      maximumHeight: PermanentStorage.maximumPreferencesHeight,
      chrome: chrome,
      visibleScreen: visible
    )
    if target != frame {
      window.setFrame(target, display: true)
    }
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
