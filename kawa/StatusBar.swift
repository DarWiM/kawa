import SwiftUI

struct MenuBarLabel: View {
  var body: some View {
    Image("StatusItemIcon")
      .renderingMode(.template)
      .resizable()
      .scaledToFit()
      .frame(width: 18, height: 18)
      .help("kawa-ng")
      .accessibilityLabel("kawa-ng")
  }
}

struct InputSourceIcon: View {
  let source: InputSource?
  let size: CGFloat

  var body: some View {
    Group {
      if let icon = source?.icon {
        Image(nsImage: icon)
          .resizable()
          .scaledToFit()
      } else {
        Image(systemName: "keyboard")
          .resizable()
          .scaledToFit()
          .symbolRenderingMode(.hierarchical)
      }
    }
    .frame(width: size, height: size)
    .accessibilityHidden(true)
  }
}
