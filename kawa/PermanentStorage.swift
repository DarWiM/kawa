import Foundation

enum PermanentStorage {
  private enum Key {
    static let showsSwitchHUD = "shows-switch-hud"
    static let interfaceLanguage = "interface-language"
    static let menuBarIconMode = "menu-bar-icon-mode"
  }

  static var showsSwitchHUD: Bool {
    get {
      guard UserDefaults.standard.object(forKey: Key.showsSwitchHUD) != nil else {
        return true
      }

      return UserDefaults.standard.bool(forKey: Key.showsSwitchHUD)
    }
    set {
      UserDefaults.standard.set(newValue, forKey: Key.showsSwitchHUD)
    }
  }

  static var menuBarIconMode: MenuBarIconMode {
    get {
      UserDefaults.standard.string(forKey: Key.menuBarIconMode)
        .flatMap(MenuBarIconMode.init(rawValue:)) ?? .kawa
    }
    set {
      UserDefaults.standard.set(newValue.rawValue, forKey: Key.menuBarIconMode)
    }
  }

  static var interfaceLanguage: InterfaceLanguage {
    get {
      UserDefaults.standard.string(forKey: Key.interfaceLanguage)
        .flatMap(InterfaceLanguage.init(rawValue:)) ?? .system
    }
    set {
      UserDefaults.standard.set(newValue.rawValue, forKey: Key.interfaceLanguage)
    }
  }
}
