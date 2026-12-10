import Foundation

enum InterfaceLanguage: String, CaseIterable {
  case system
  case english = "en"
  case russian = "ru"
  case simplifiedChinese = "zh-Hans"

  private static let supported = [english.rawValue, russian.rawValue, simplifiedChinese.rawValue]

  var explicitName: String? {
    switch self {
    case .system: nil
    case .english: "English"
    case .russian: "Русский"
    case .simplifiedChinese: "简体中文"
    }
  }

  func resolve(using preferences: [String]) -> String {
    if self != .system {
      return rawValue
    }
    return Bundle.preferredLocalizations(from: Self.supported, forPreferences: preferences).first
      ?? Self.english.rawValue
  }
}

struct InterfaceText {
  private let translations: Bundle?

  init(_ language: InterfaceLanguage, bundle: Bundle = .main, preferences: [String] = Locale.preferredLanguages) {
    let locale = language.resolve(using: preferences)
    translations = bundle.url(forResource: locale, withExtension: "lproj").flatMap(Bundle.init(url:))
  }

  func callAsFunction(_ key: String) -> String {
    translations?.localizedString(forKey: key, value: key, table: nil) ?? key
  }
}
