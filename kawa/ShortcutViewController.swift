import AppKit

@MainActor
final class StatusMenuController: NSObject, NSMenuDelegate {
  let menu = NSMenu()
  private let model: InputSourceManager

  init(model: InputSourceManager) {
    self.model = model
    super.init()
    menu.autoenablesItems = false
    menu.delegate = self
  }

  func menuNeedsUpdate(_ menu: NSMenu) {
    menu.removeAllItems()
    menu.addItem(.sectionHeader(title: model.text("Input Sources")))

    if model.sources.isEmpty {
      addInfo(model.text("No selectable input sources found"))
    } else {
      for source in model.sources {
        let item = addCommand(source.name, action: #selector(selectSource(_:)))
        item.representedObject = source.id
        item.state = source.id == model.selectedSourceID ? .on : .off
      }
    }

    if !model.hasConfiguredShortcuts {
      addInfo(model.text("No global shortcuts set"))
    }

    menu.addItem(.separator())
    addCommand(model.text("Settings…"), action: #selector(showSettings), key: ",")
    addCommand(model.text("Refresh Input Sources"), action: #selector(refreshSources))
    menu.addItem(.separator())
    addCommand(model.text("Quit Kawa"), action: #selector(quit), key: "q")
  }

  private func addInfo(_ title: String) {
    let item = NSMenuItem(title: title, action: nil, keyEquivalent: "")
    item.isEnabled = false
    menu.addItem(item)
  }

  @discardableResult
  private func addCommand(_ title: String, action: Selector, key: String = "") -> NSMenuItem {
    let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
    item.target = self
    menu.addItem(item)
    return item
  }

  @objc private func selectSource(_ sender: NSMenuItem) {
    if let id = sender.representedObject as? String,
       let source = model.sources.first(where: { $0.id == id }) {
      model.select(source)
    }
  }

  @objc private func showSettings() {
    PreferencesWindowController.shared.show(model: model)
  }

  @objc private func refreshSources() {
    model.refreshSources()
  }

  @objc private func quit() {
    NSApp.terminate(nil)
  }
}
