import CoreGraphics

enum PreferencesSizing {
  static let width: CGFloat = 560
  static let minimumHeight: CGFloat = 240
  static let defaultMaximumHeight: CGFloat = 540
  static let gripHeight: CGFloat = 30

  static func availableHeight(chrome: CGFloat, visibleScreen: CGRect) -> CGFloat {
    max(0, visibleScreen.height - chrome)
  }

  static func frame(
    current: CGRect,
    measuredHeight: CGFloat,
    maximumHeight: CGFloat,
    chrome: CGFloat,
    visibleScreen: CGRect
  ) -> CGRect {
    let available = availableHeight(chrome: chrome, visibleScreen: visibleScreen)
    let contentHeight = min(max(minimumHeight, measuredHeight), maximumHeight, available)
    let height = min(visibleScreen.height, contentHeight + chrome)
    let y = min(max(current.maxY - height, visibleScreen.minY), visibleScreen.maxY - height)
    return CGRect(x: current.minX, y: y, width: width, height: height)
  }

  static func draggedFrame(
    initial: CGRect,
    delta: CGFloat,
    minimumFrameHeight: CGFloat,
    visibleScreen: CGRect
  ) -> CGRect {
    let top = min(initial.maxY, visibleScreen.maxY)
    let height = min(max(initial.height + delta, minimumFrameHeight), top - visibleScreen.minY)
    return CGRect(x: initial.minX, y: top - height, width: initial.width, height: height)
  }
}
