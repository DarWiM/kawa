import CoreServices
import Foundation

enum MenuBarIconMode: String, CaseIterable {
  case kawa
  case inputSource
  case hidden

  var titleKey: String {
    switch self {
    case .kawa: "Kawa Icon"
    case .inputSource: "Current Input Source"
    case .hidden: "Hidden"
    }
  }
}

struct InputSourceBadge {
  let name: String
  private let code: String?

  init(name: String, primaryLanguage: String?) {
    self.name = name
    code = primaryLanguage.flatMap { identifier in
      guard let languageCode = Locale.Language(identifier: identifier).languageCode?.identifier,
            languageCode != "und" else { return nil }
      return languageCode.uppercased()
    }
  }

  func title(among alternatives: some Sequence<Self>) -> String {
    guard let code, !alternatives.contains(where: { $0.code == code }) else { return name }
    return code
  }
}

enum LaunchPresentation {
  static func opensSettings(for event: NSAppleEventDescriptor?) -> Bool {
    guard event?.eventClass == AEEventClass(kCoreEventClass),
          event?.eventID == AEEventID(kAEOpenApplication) else {
      return true
    }
    return event?.paramDescriptor(forKeyword: AEKeyword(keyAEPropData))?.enumCodeValue
      != OSType(keyAELaunchedAsLogInItem)
  }
}
