// WinnerHeadlineText.swift
//
// The large "<name> Wins!" text on the winner screen. On a narrow column, such
// as one half of a folded dual-screen iPhone, a long name like "Computer" would
// otherwise be split in the middle of the word.

import SwiftUI

/// Winner headline that only wraps between words. It picks the largest of a few
/// font sizes at which the longest word still fits on one line.
struct WinnerHeadlineText: View {
    let text: String
    let colors: [Color]

    @ScaledMetric private var baseSize: CGFloat = 56

    /// Font sizes to try, largest first, as fractions of the base size.
    private static let scales: [CGFloat] = [1, 0.85, 0.72, 0.6, 0.5, 0.42]

    private var words: [String] {
        text.split(separator: " ").map(String.init)
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            ForEach(Self.scales, id: \.self) { scale in
                candidate(size: baseSize * scale)
            }
        }
    }

    /// One size option. Its ideal width is the width of its widest word, so
    /// `ViewThatFits` accepts it only if no word has to be broken; the visible
    /// text then wraps freely between words.
    private func candidate(size: CGFloat) -> some View {
        let font = Font.system(size: size, weight: .bold, design: .rounded)
        return ZStack {
            VStack {
                ForEach(words.enumerated(), id: \.offset) { _, word in
                    Text(verbatim: word)
                        .fixedSize()
                }
            }
            .hidden()
            .frame(height: 0)
            .accessibilityHidden(true)

            Text(verbatim: text)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(idealWidth: 0, maxWidth: .infinity)
                .foregroundStyle(
                    LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing)
                )
        }
        .font(font)
    }
}
