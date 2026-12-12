import Foundation

struct InterfaceText {
  private let locale = Locale(identifier: Bundle.main.preferredLocalizations.first ?? "en")

  func callAsFunction(_ key: String) -> String {
    Bundle.main.localizedString(forKey: key, value: key, table: nil)
  }

  func languageName(_ code: String) -> String {
    locale.localizedString(forLanguageCode: code) ?? code
  }
}
