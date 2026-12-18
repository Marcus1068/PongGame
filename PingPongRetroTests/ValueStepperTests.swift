// ValueStepperTests.swift
//
// Checks the step arithmetic behind the tvOS minus and plus buttons.

import Testing
@testable import PingPongRetro

struct ValueStepperTests {
    @Test func stepsUpAndDownOnTheGrid() {
        #expect(abs(ValueStepper.stepped(1.0, by: 0.1, in: 0.5 ... 2.0) - 1.1) < 0.0001)
        #expect(abs(ValueStepper.stepped(1.0, by: -0.1, in: 0.5 ... 2.0) - 0.9) < 0.0001)
    }

    @Test func repeatedStepsDoNotDrift() {
        var value = 0.0
        for _ in 0 ..< 7 { value = ValueStepper.stepped(value, by: 0.1, in: 0 ... 1) }
        #expect(abs(value - 0.7) < 0.0000001)
    }

    @Test func offGridValuesSnapToTheNextStep() {
        #expect(abs(ValueStepper.stepped(0.437, by: 0.1, in: 0 ... 1) - 0.5) < 0.0001)
    }

    @Test func valuesStayInsideTheRange() {
        #expect(ValueStepper.stepped(1.0, by: 0.1, in: 0 ... 1) == 1.0)
        #expect(ValueStepper.stepped(0.5, by: -0.1, in: 0.5 ... 2.0) == 0.5)
    }
}
