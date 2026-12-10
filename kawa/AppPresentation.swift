import CoreServices
import Foundation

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
