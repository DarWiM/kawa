import AppKit
import SwiftUI

struct PreferencesView: View {
  @ObservedObject var model: InputSourceManager

  var body: some View {
    PreferencesTabs(shortcuts: shortcutsPane, general: generalPane)
      .frame(width: 560, height: 420)
    .alert(
      "操作未完成",
      isPresented: Binding(
        get: { model.errorMessage != nil },
        set: { isPresented in
          if !isPresented {
            model.clearError()
          }
        }
      )
    ) {
      Button("好") {
        model.clearError()
      }
    } message: {
      Text(model.errorMessage ?? "未知错误")
    }
  }

  private var shortcutsPane: some View {
    Form {
      Section {
        ForEach(model.sources) { source in
          SourceShortcutRow(
            source: source,
            allSources: model.sources,
            onChange: {
              model.shortcutsDidChange()
            }
          )
        }
      } header: {
        Text("为常用输入法分别设置全局快捷键")
      } footer: {
        Text("快捷键在其他应用位于前台时同样有效，且不需要辅助功能权限。")
      }
    }
    .formStyle(.grouped)
    .padding(.top, 8)
  }

  private var generalPane: some View {
    Form {
      Section("启动") {
        Toggle(
          "登录时启动 kawa-ng",
          isOn: Binding(
            get: { model.launchesAtLogin },
            set: { enabled in
              model.setLaunchesAtLogin(enabled)
            }
          )
        )
      }

      Section("切换反馈") {
        Toggle("显示输入法切换提示", isOn: $model.showsSwitchHUD)
        Text("提示不会抢占键盘焦点，并会在短暂停留后自动消失。")
          .font(.caption)
          .foregroundStyle(.secondary)
      }

      Section {
        Button("刷新输入法列表") {
          model.refreshSources()
        }
      }
    }
    .formStyle(.grouped)
    .padding(.top, 8)
  }
}

private struct PreferencesTabs<Shortcuts: View, General: View>: NSViewControllerRepresentable {
  let shortcuts: Shortcuts
  let general: General

  func makeNSViewController(context: Context) -> NSTabViewController {
    let controller = NSTabViewController()
    // 系统原生的工具栏标签页（类似“系统偏好设置”）：图标 + 文字居中在标题栏。
    controller.tabStyle = .toolbar
    // AppKit defaults to a crossfade. Settings tabs should respond immediately.
    controller.transitionOptions = []
    controller.canPropagateSelectedChildViewControllerTitle = false
    controller.addTabViewItem(makeTab(title: "快捷键", symbol: "command", content: shortcuts))
    controller.addTabViewItem(makeTab(title: "通用", symbol: "gearshape", content: general))
    return controller
  }

  func updateNSViewController(_ controller: NSTabViewController, context: Context) {
    // Update the existing hosts so tab switches retain the forms and recorder controls.
    (controller.tabViewItems[0].viewController as? NSHostingController<Shortcuts>)?.rootView = shortcuts
    (controller.tabViewItems[1].viewController as? NSHostingController<General>)?.rootView = general
  }

  private func makeTab<Content: View>(
    title: String,
    symbol: String,
    content: Content
  ) -> NSTabViewItem {
    let host = NSHostingController(rootView: content)
    host.sizingOptions = []
    let item = NSTabViewItem(viewController: host)
    item.label = title
    item.image = NSImage(systemSymbolName: symbol, accessibilityDescription: title)
    return item
  }
}
