import Carbon
import Foundation

extension TISInputSource {
  private func kawaProperty<T>(_ key: CFString, as type: T.Type = T.self) -> T? {
    guard let pointer = TISGetInputSourceProperty(self, key) else {
      return nil
    }

    return Unmanaged<AnyObject>.fromOpaque(pointer).takeUnretainedValue() as? T
  }

  var kawaIdentifier: String? {
    kawaProperty(kTISPropertyInputSourceID)
  }

  var kawaLocalizedName: String? {
    kawaProperty(kTISPropertyLocalizedName)
  }

  var kawaCategory: String? {
    kawaProperty(kTISPropertyInputSourceCategory)
  }

  var kawaIsSelectable: Bool {
    if let value: Bool = kawaProperty(kTISPropertyInputSourceIsSelectCapable) {
      return value
    }

    if let value: NSNumber = kawaProperty(kTISPropertyInputSourceIsSelectCapable) {
      return value.boolValue
    }

    return false
  }

  var kawaLanguages: [String] {
    kawaProperty(kTISPropertyInputSourceLanguages) ?? []
  }

  var kawaIconURL: URL? {
    kawaProperty(kTISPropertyIconImageURL)
  }
}
