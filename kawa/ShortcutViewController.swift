import AppKit
import SwiftUI

struct MenuBarContentView: View {
  @ObservedObject var model: InputSourceManager

  var body: some View {
    Section(model.text("Input Sources")) {
      if model.sources.isEmpty {
        Text(model.text("No selectable input sources found"))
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
      Text(model.text("No global shortcuts set"))
    }

    Divider()

    Button(model.text("Settings…")) {
      PreferencesWindowController.shared.show(model: model)
    }
    .keyboardShortcut(",", modifiers: .command)

    Button(model.text("Refresh Input Sources")) {
      model.refreshSources()
    }

    Divider()

    Button(model.text("Quit Kawa")) {
      NSApp.terminate(nil)
    }
    .keyboardShortcut("q", modifiers: .command)
  }
}
