// SettingsToggleRow.swift
//
// Toggle with a title and an explanatory subtitle, used on the Options screen.

import SwiftUI

/// A toggle labeled with a headline and a secondary description.
struct SettingsToggleRow: View {
    let title: Text
    let subtitle: Text
    @Binding var isOn: Bool

    init(title: LocalizedStringKey, subtitle: LocalizedStringKey, isOn: Binding<Bool>) {
        self.title = Text(title)
        self.subtitle = Text(subtitle)
        _isOn = isOn
    }

    init(title: LocalizedStringResource, detail: LocalizedStringResource, isOn: Binding<Bool>) {
        self.title = Text(title)
        self.subtitle = Text(detail)
        _isOn = isOn
    }

    var body: some View {
        Toggle(isOn: $isOn) {
            VStack(alignment: .leading, spacing: 4) {
                title
                    .font(.headline)
                subtitle
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
