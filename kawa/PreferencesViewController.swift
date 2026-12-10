import AppKit
import SwiftUI

struct PreferencesView: View {
  @ObservedObject var model: InputSourceManager
  @State private var didChooseLanguage = false

  var body: some View {
    PreferencesTabs(
      shortcuts: shortcutsPane,
      general: generalPane,
      shortcutsTitle: model.text("Shortcuts"),
      generalTitle: model.text("General"),
      initialTab: didChooseLanguage ? 1 : 0
    )
      .id(model.interfaceLanguage)
      .frame(width: 560, height: 420)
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
    .onChange(of: model.interfaceLanguage) {
      PreferencesWindowController.shared.window?.title = model.text("Kawa — Settings")
    }
  }

  private var shortcutsPane: some View {
    Form {
      Section {
        ForEach(model.sources) { source in
          SourceShortcutRow(
            source: source,
            allSources: model.sources,
            text: model.text
          )
        }
      } header: {
        Text(model.text("Set a global shortcut for each input source"))
      } footer: {
        Text(model.text("Shortcuts work in other apps without Accessibility permission."))
      }
    }
    .formStyle(.grouped)
    .padding(.top, 8)
  }

  private var generalPane: some View {
    Form {
      Section(model.text("Appearance")) {
        Picker(
          model.text("Interface Language"),
          selection: Binding(
            get: { model.interfaceLanguage },
            set: { language in
              didChooseLanguage = true
              model.interfaceLanguage = language
            }
          )
        ) {
          ForEach(InterfaceLanguage.allCases, id: \.self) { language in
            Text(language.explicitName ?? model.text("System Default"))
          }
        }
        .pickerStyle(.menu)

        Picker(model.text("Menu Bar Icon"), selection: $model.menuBarIconMode) {
          ForEach(MenuBarIconMode.allCases, id: \.self) { mode in
            Text(model.text(mode.titleKey)).tag(mode)
          }
        }
        .pickerStyle(.menu)
      }

      Section(model.text("Startup")) {
        Toggle(
          model.text("Launch at Login"),
          isOn: Binding(
            get: { model.launchesAtLogin },
            set: { enabled in
              model.setLaunchesAtLogin(enabled)
            }
          )
        )
      }

      Section(model.text("Switching Feedback")) {
        Toggle(model.text("Show Input Source Overlay"), isOn: $model.showsSwitchHUD)
        Text(model.text("The overlay disappears automatically without taking keyboard focus."))
          .font(.caption)
          .foregroundStyle(.secondary)
      }

      Section {
        Button(model.text("Refresh Input Sources")) {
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
  let shortcutsTitle: String
  let generalTitle: String
  let initialTab: Int

  func makeNSViewController(context: Context) -> NSTabViewController {
    let controller = NSTabViewController()
    // 系统原生的工具栏标签页（类似“系统偏好设置”）：图标 + 文字居中在标题栏。
    controller.tabStyle = .toolbar
    // AppKit defaults to a crossfade. Settings tabs should respond immediately.
    controller.transitionOptions = []
    controller.canPropagateSelectedChildViewControllerTitle = false
    controller.addTabViewItem(makeTab(title: shortcutsTitle, symbol: "command", content: shortcuts))
    controller.addTabViewItem(makeTab(title: generalTitle, symbol: "gearshape", content: general))
    controller.selectedTabViewItemIndex = initialTab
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
