import AppKit
import SwiftUI

struct PreferencesView: View {
  @ObservedObject var model: InputSourceManager
  let onPreferredHeight: (CGFloat) -> Void

  var body: some View {
    VStack(spacing: 0) {
      PreferencesTabs(
        shortcuts: shortcutsPane,
        general: generalPane,
        shortcutsTitle: model.text("Shortcuts"),
        generalTitle: model.text("General"),
        onPreferredHeight: { onPreferredHeight($0 + PreferencesSizing.gripHeight) }
      )

      HStack(spacing: 12) {
        Label(model.text("Drag to set the maximum window height"), systemImage: "arrow.up.and.down")
          .font(.caption)
          .foregroundStyle(.secondary)
          .frame(maxWidth: .infinity)
          .frame(height: PreferencesSizing.gripHeight)
          .overlay { HeightGrip() }
        Button(model.text("Quit Kawa")) {
          NSApp.terminate(nil)
        }
      }
      .padding(.horizontal, 12)
      .frame(height: PreferencesSizing.gripHeight)
      .background(.bar)
      .overlay(alignment: .top) { Divider() }
    }
    .frame(width: PreferencesSizing.width)
    .alert(
      model.text("Could Not Complete the Action"),
      isPresented: Binding(
        get: { model.errorMessage != nil },
        set: { isPresented in
          if !isPresented {
            model.clearError()
          }
        }
      )
    ) {
      Button(model.text("OK")) {
        model.clearError()
      }
    } message: {
      Text(model.errorMessage ?? model.text("Unknown error"))
    }
  }

  private var shortcutsPane: some View {
    VStack(alignment: .leading, spacing: 8) {
      GroupBox(model.text("Set a global shortcut for each input source")) {
        VStack(spacing: 0) {
          ForEach(model.sources) { source in
            SourceShortcutRow(source: source, allSources: model.sources, text: model.text)
            if source.id != model.sources.last?.id {
              Divider()
            }
          }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      }
      Text(model.text("Shortcuts work in other apps without Accessibility permission."))
        .font(.caption)
        .foregroundStyle(.secondary)
    }
  }

  private var generalPane: some View {
    VStack(alignment: .leading, spacing: 12) {
      GroupBox(model.text("Menu Bar Icon")) {
        menuBarModeButtons
      }

      GroupBox(model.text("Interface Language")) {
        VStack(alignment: .leading, spacing: 8) {
          Text(verbatim: "English · Русский · 简体中文")
          if let settings = URL(string: "x-apple.systempreferences:com.apple.Localization-Settings.extension") {
            Link(model.text("Open Language & Region"), destination: settings)
          }
          Text(model.text("In System Settings → General → Language & Region, add Kawa under Applications, choose a language, then reopen Kawa."))
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      }

      GroupBox(model.text("Startup")) {
        Toggle(
          model.text("Launch at Login"),
          isOn: Binding(
            get: { model.launchesAtLogin },
            set: { enabled in
              model.setLaunchesAtLogin(enabled)
            }
          )
        )
        .frame(maxWidth: .infinity, alignment: .leading)
      }

      GroupBox(model.text("Switching Feedback")) {
        VStack(alignment: .leading, spacing: 4) {
          Toggle(model.text("Show Input Source Overlay"), isOn: $model.showsSwitchHUD)
          Text(model.text("The overlay disappears automatically without taking keyboard focus."))
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
      }

      Button(model.text("Refresh Input Sources")) {
        model.refreshSources()
      }
    }
  }

  private var menuBarModeButtons: some View {
    let sourceTitle = model.sources.first { $0.id == model.selectedSourceID }?.menuBarTitle(among: model.sources)
    return HStack(spacing: 8) {
      ForEach(MenuBarIconMode.allCases, id: \.self) { mode in
        let isSelected = model.menuBarIconMode == mode
        Button {
          model.menuBarIconMode = mode
        } label: {
          VStack(spacing: 6) {
            ZStack {
              Capsule().fill(Color.primary.opacity(0.07))
              if mode == .inputSource, let sourceTitle {
                Text(sourceTitle)
                  .lineLimit(1)
                  .padding(.horizontal, 8)
              } else if mode != .hidden {
                Image("StatusItemIcon")
                  .resizable()
                  .scaledToFit()
                  .frame(width: 20, height: 20)
              }
            }
            .frame(height: 26)
            .accessibilityHidden(true)

            Text(model.text(mode.titleKey))
              .lineLimit(1)
          }
          .frame(maxWidth: .infinity)
          .padding(.vertical, 4)
        }
        .overlay {
          if isSelected {
            let outline = RoundedRectangle(cornerRadius: 6)
            outline.fill(Color.accentColor.opacity(0.16))
              .overlay { outline.strokeBorder(Color.accentColor, lineWidth: 2) }
              .allowsHitTesting(false)
          }
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
      }
    }
    .buttonStyle(.bordered)
  }
}

private struct PreferencesTabs<Shortcuts: View, General: View>: NSViewControllerRepresentable {
  let shortcuts: Shortcuts
  let general: General
  let shortcutsTitle: String
  let generalTitle: String
  let onPreferredHeight: (CGFloat) -> Void

  func makeNSViewController(context: Context) -> MeasuredTabsController {
    let controller = MeasuredTabsController(onPreferredHeight: onPreferredHeight)
    // 系统原生的工具栏标签页（类似“系统偏好设置”）：图标 + 文字居中在标题栏。
    controller.tabStyle = .toolbar
    // AppKit defaults to a crossfade. Settings tabs should respond immediately.
    controller.transitionOptions = []
    controller.canPropagateSelectedChildViewControllerTitle = false
    controller.addTabViewItem(makeTab(title: shortcutsTitle, symbol: "command", content: shortcuts, index: 0, controller: controller))
    controller.addTabViewItem(makeTab(title: generalTitle, symbol: "gearshape", content: general, index: 1, controller: controller))
    return controller
  }

  func updateNSViewController(_ controller: MeasuredTabsController, context: Context) {
    let shortcutHost = controller.tabViewItems[0].viewController as? NSHostingController<MeasuredPane<Shortcuts>>
    shortcutHost?.rootView = pane(shortcuts, index: 0, controller: controller)
    let generalHost = controller.tabViewItems[1].viewController as? NSHostingController<MeasuredPane<General>>
    generalHost?.rootView = pane(general, index: 1, controller: controller)
  }

  private func makeTab<Content: View>(
    title: String,
    symbol: String,
    content: Content,
    index: Int,
    controller: MeasuredTabsController
  ) -> NSTabViewItem {
    let host = NSHostingController(rootView: pane(content, index: index, controller: controller))
    host.sizingOptions = []
    let item = NSTabViewItem(viewController: host)
    item.label = title
    item.image = NSImage(systemSymbolName: symbol, accessibilityDescription: title)
    return item
  }

  private func pane<Content: View>(
    _ content: Content,
    index: Int,
    controller: MeasuredTabsController
  ) -> MeasuredPane<Content> {
    MeasuredPane(content: content) { [weak controller] height in
      controller?.report(height, for: index)
    }
  }
}

@MainActor
private final class MeasuredTabsController: NSTabViewController {
  private let onPreferredHeight: (CGFloat) -> Void
  private var heights: [Int: CGFloat] = [:]

  init(onPreferredHeight: @escaping (CGFloat) -> Void) {
    self.onPreferredHeight = onPreferredHeight
    super.init(nibName: nil, bundle: nil)
  }

  @available(*, unavailable)
  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func tabView(_ tabView: NSTabView, didSelect tabViewItem: NSTabViewItem?) {
    super.tabView(tabView, didSelect: tabViewItem)
    if let item = tabViewItem, let index = tabViewItems.firstIndex(of: item), let height = heights[index] {
      onPreferredHeight(height)
    }
  }

  func report(_ height: CGFloat, for index: Int) {
    heights[index] = height
    if index == selectedTabViewItemIndex {
      onPreferredHeight(height)
    }
  }
}

private struct MeasuredPane<Content: View>: View {
  let content: Content
  let onHeightChange: (CGFloat) -> Void

  var body: some View {
    ScrollView {
      content
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .onGeometryChange(for: CGFloat.self) { $0.size.height.rounded(.up) } action: { height in
          onHeightChange(height)
        }
    }
  }
}

private struct HeightGrip: NSViewRepresentable {
  func makeNSView(context: Context) -> GripView {
    GripView()
  }

  func updateNSView(_ nsView: GripView, context: Context) {}

  final class GripView: NSView {
    override var mouseDownCanMoveWindow: Bool { false }

    override func resetCursorRects() {
      super.resetCursorRects()
      if #available(macOS 15, *) {
        addCursorRect(bounds, cursor: .frameResize(position: .bottom, directions: .all))
      } else {
        addCursorRect(bounds, cursor: .resizeUpDown)
      }
    }

    override func mouseDown(with event: NSEvent) {
      if let window {
        PreferencesWindowController.shared.beginGripDrag(at: window.convertPoint(toScreen: event.locationInWindow).y)
      }
    }

    override func mouseDragged(with event: NSEvent) {
      if let window {
        PreferencesWindowController.shared.moveGrip(to: window.convertPoint(toScreen: event.locationInWindow).y)
      }
    }

    override func mouseUp(with event: NSEvent) {
      PreferencesWindowController.shared.endGripDrag()
    }
  }
}
