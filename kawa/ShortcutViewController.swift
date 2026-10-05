import AppKit
import SwiftUI

struct MenuBarContentView: View {
  @ObservedObject var model: InputSourceManager

  var body: some View {
    Section("输入法") {
      if model.sources.isEmpty {
        Text("未找到可切换的输入法")
      } else {
        ForEach(model.sources) { source in
          Button {
            model.select(source)
          } label: {
            HStack {
              if source.id == model.selectedSourceID {
                Image(systemName: "checkmark")
              }

              Text(source.name)
            }
          }
        }
      }
    }

    if !model.hasConfiguredShortcuts {
      Text("尚未设置全局快捷键")
    }

    Divider()

    Button("设置…") {
      PreferencesWindowController.shared.show(model: model)
    }
    .keyboardShortcut(",", modifiers: .command)

    Button("刷新输入法列表") {
      model.refreshSources()
    }

    Divider()

    Button("退出 kawa-ng") {
      NSApp.terminate(nil)
    }
    .keyboardShortcut("q", modifiers: .command)
  }
}
