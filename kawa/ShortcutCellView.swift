import KeyboardShortcuts
import SwiftUI

struct SourceShortcutRow: View {
  let source: InputSource
  let allSources: [InputSource]
  let text: InterfaceText
  let onChange: () -> Void

  var body: some View {
    HStack(spacing: 12) {
      InputSourceIcon(source: source, size: 28)

      VStack(alignment: .leading, spacing: 2) {
        Text(source.name)
          .font(.body.weight(.medium))

        if !source.languageSummary.isEmpty {
          Text(source.languageSummary)
            .font(.caption)
            .foregroundStyle(.secondary)
        }
      }

      Spacer(minLength: 20)

      KeyboardShortcuts.Recorder(for: source.shortcutName) { _ in
        onChange()
      }
      .shortcutValidation { shortcut in
        if let conflict = allSources.first(where: {
          $0.id != source.id && KeyboardShortcuts.getShortcut(for: $0.shortcutName) == shortcut
        }) {
          return .disallow(reason: String(format: text("This shortcut is already used for “%@”."), conflict.name))
        }

        return .allow
      }
      .frame(width: 150)
    }
    .padding(.vertical, 5)
  }
}
