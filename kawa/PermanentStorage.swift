import Foundation

enum PermanentStorage {
  private enum Key {
    static let showsSwitchHUD = "shows-switch-hud"
    static let hasCompletedOnboarding = "has-completed-onboarding"
    static let interfaceLanguage = "interface-language"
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

  static var hasCompletedOnboarding: Bool {
    get {
      UserDefaults.standard.bool(forKey: Key.hasCompletedOnboarding)
    }
    set {
      UserDefaults.standard.set(newValue, forKey: Key.hasCompletedOnboarding)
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
