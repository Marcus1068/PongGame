// TVTipViewStyle.swift
//
// Look of the start screen's tips on Apple TV, where the system style gives
// the popover too little height and cuts off all but the first lines.

#if os(tvOS)
import SwiftUI
import TipKit

/// A tip that is as tall as its whole text. It leaves out buttons, because
/// the remote can't move focus into a tip.
struct TVTipViewStyle: TipViewStyle {
    /// tvOS caps tip popovers at 375 points wide and takes only the height
    /// from the tip, so text and padding together have to stay within that.
    private static let contentWidth: CGFloat = 331
    private static let padding: CGFloat = 22

    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            configuration.title?
                .font(.callout.bold())
            configuration.message?
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .multilineTextAlignment(.leading)
        .frame(width: Self.contentWidth, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(Self.padding)
    }
}
#endif
