// GamepadMenuTests.swift
//
// Checks how controller input becomes menu commands and how the selection
// moves on each screen.

import Testing
@testable import PingPongRetro

struct GamepadMenuTests {
    @Test func aCommandFiresOnceWhenItsInputGoesDown() {
        var reader = GamepadMenuReader()
        #expect(reader.commands(held: [.activate], at: 0) == [.activate])
        #expect(reader.commands(held: [.activate], at: 1).isEmpty)
        #expect(reader.commands(held: [], at: 1.1).isEmpty)
        #expect(reader.commands(held: [.activate], at: 1.2) == [.activate])
    }

    @Test func heldDirectionsRepeatAfterADelay() {
        var reader = GamepadMenuReader()
        #expect(reader.commands(held: [.moveDown], at: 0) == [.moveDown])
        #expect(reader.commands(held: [.moveDown], at: GamepadMenuReader.repeatDelay - 0.01).isEmpty)
        #expect(reader.commands(held: [.moveDown], at: GamepadMenuReader.repeatDelay) == [.moveDown])
        let nextRepeat = GamepadMenuReader.repeatDelay + GamepadMenuReader.repeatInterval
        #expect(reader.commands(held: [.moveDown], at: nextRepeat - 0.01).isEmpty)
        #expect(reader.commands(held: [.moveDown], at: nextRepeat) == [.moveDown])
    }

    @Test func releasingADirectionResetsItsRepeat() {
        var reader = GamepadMenuReader()
        _ = reader.commands(held: [.moveLeft], at: 0)
        _ = reader.commands(held: [], at: 0.2)
        #expect(reader.commands(held: [.moveLeft], at: 0.3) == [.moveLeft])
        #expect(reader.commands(held: [.moveLeft], at: 0.5).isEmpty)
    }

    @Test func linearSelectionStartsAtTheFirstItemAndStopsAtTheEnds() {
        let items = ["a", "b", "c"]
        #expect(MenuNavigation.moved(from: nil, by: 1, in: items) == "a")
        #expect(MenuNavigation.moved(from: "a", by: 1, in: items) == "b")
        #expect(MenuNavigation.moved(from: "c", by: 1, in: items) == "c")
        #expect(MenuNavigation.moved(from: "a", by: -1, in: items) == "a")
        #expect(MenuNavigation.moved(from: "gone", by: 1, in: items) == "a")
    }

    @Test func valuesStepWithOrWithoutWrapping() {
        let values = [3, 5, 7]
        #expect(MenuNavigation.stepped(7, by: 1, in: values, wrapping: false) == 7)
        #expect(MenuNavigation.stepped(7, by: 1, in: values, wrapping: true) == 3)
        #expect(MenuNavigation.stepped(3, by: -1, in: values, wrapping: true) == 7)
        #expect(MenuNavigation.stepped(4, by: 1, in: values, wrapping: false) == 3)
    }

    @Test func startScreenFollowsItsLayout() {
        #expect(StartScreenTarget.moved(from: nil, by: .moveRight) == .mode(.onePlayer))
        #expect(StartScreenTarget.moved(from: .mode(.onePlayer), by: .moveRight) == .mode(.twoPlayers))
        #expect(StartScreenTarget.moved(from: .mode(.twoPlayers), by: .moveUp) == .settings)
        #expect(StartScreenTarget.moved(from: .settings, by: .moveLeft) == .settings)
        #expect(StartScreenTarget.moved(from: .settings, by: .moveDown) == .mode(.onePlayer))
        // Endless is the third card in the row.
        #expect(StartScreenTarget.moved(from: .mode(.twoPlayers), by: .moveRight) == .mode(.endless))
        #expect(StartScreenTarget.moved(from: .mode(.endless), by: .moveRight) == .mode(.endless))
        #expect(StartScreenTarget.moved(from: .mode(.endless), by: .moveLeft) == .mode(.twoPlayers))
        #expect(StartScreenTarget.moved(from: .mode(.onePlayer), by: .moveLeft) == .mode(.onePlayer))
        #expect(StartScreenTarget.moved(from: .mode(.endless), by: .moveDown) == .mode(.endless))
        #expect(StartScreenTarget.moved(from: .mode(.endless), by: .moveUp) == .settings)
    }

    @Test func quitSitsRightOfSettingsOnTheMac() {
        #expect(StartScreenTarget.moved(from: .settings, by: .moveRight, hasQuit: true) == .quit)
        #expect(StartScreenTarget.moved(from: .quit, by: .moveRight, hasQuit: true) == .quit)
        #expect(StartScreenTarget.moved(from: .quit, by: .moveUp, hasQuit: true) == .quit)
        #expect(StartScreenTarget.moved(from: .quit, by: .moveLeft, hasQuit: true) == .settings)
        #expect(StartScreenTarget.moved(from: .quit, by: .moveDown, hasQuit: true) == .mode(.onePlayer))
        // Without Quit, Settings stays put.
        #expect(StartScreenTarget.moved(from: .settings, by: .moveRight, hasQuit: false) == .settings)
    }

    @Test func pauseScreenMovesBetweenResumeAndTheToolbar() {
        #expect(PauseMenuTarget.moved(from: .resume, by: .moveLeft, canReplay: false) == .resume)
        #expect(PauseMenuTarget.moved(from: .resume, by: .moveUp, canReplay: false) == .newMatch)
        #expect(PauseMenuTarget.moved(from: .resume, by: .moveDown, canReplay: false) == .endMatch)
        #expect(PauseMenuTarget.moved(from: .endMatch, by: .moveDown, canReplay: false) == .endMatch)
        #expect(PauseMenuTarget.moved(from: .endMatch, by: .moveLeft, canReplay: false) == .endMatch)
        #expect(PauseMenuTarget.moved(from: .endMatch, by: .moveUp, canReplay: false) == .resume)
        #expect(PauseMenuTarget.moved(from: .newMatch, by: .moveRight, canReplay: false) == .stats)
        #expect(PauseMenuTarget.moved(from: .newMatch, by: .moveRight, canReplay: true) == .replay)
        #expect(PauseMenuTarget.moved(from: .settings, by: .moveRight, canReplay: true) == .settings)
        #expect(PauseMenuTarget.moved(from: .about, by: .moveDown, canReplay: true) == .resume)
        // A replay button that disappeared hands the selection back to Resume.
        #expect(PauseMenuTarget.moved(from: .replay, by: .moveLeft, canReplay: false) == .resume)
    }

    @Test func winnerScreenOffersReplayOnlyWithASavedPoint() {
        #expect(WinnerTarget.items(canReplay: false) == [.playAgain, .stats])
        #expect(WinnerTarget.items(canReplay: true) == [.playAgain, .stats, .replay])
        #expect(WinnerTarget.items(canReplay: false, isEndless: true) == [.playAgain, .changeMode, .stats])
        #expect(WinnerTarget.items(canReplay: true, isEndless: true) == [.playAgain, .changeMode, .stats, .replay])
    }
}
