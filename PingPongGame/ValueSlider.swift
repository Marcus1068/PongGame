// ValueSlider.swift
//
// A slider that also works on Apple TV. tvOS has no `Slider`, so there the
// value is changed in fixed steps with minus and plus buttons, which the
// Siri Remote can reach through focus.

import SwiftUI

/// Adjusts a number within a range: a slider where available, otherwise
/// minus and plus buttons.
struct ValueSlider: View {
    @Binding var value: Double
    let range: ClosedRange<Double>
    /// Snap interval for the slider; `nil` lets it move freely.
    var sliderStep: Double?
    /// Amount one button press changes the value on tvOS.
    let buttonStep: Double

    var body: some View {
        #if os(tvOS)
        HStack(spacing: 24) {
            Button("Decrease", systemImage: "minus") {
                value = ValueStepper.stepped(value, by: -buttonStep, in: range)
            }
            .labelStyle(.iconOnly)
            .disabled(value <= range.lowerBound)

            Button("Increase", systemImage: "plus") {
                value = ValueStepper.stepped(value, by: buttonStep, in: range)
            }
            .labelStyle(.iconOnly)
            .disabled(value >= range.upperBound)
        }
        #else
        if let sliderStep {
            Slider(value: $value, in: range, step: sliderStep)
        } else {
            Slider(value: $value, in: range)
        }
        #endif
    }
}
