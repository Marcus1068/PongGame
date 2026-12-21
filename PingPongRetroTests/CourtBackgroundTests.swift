// CourtBackgroundTests.swift
//
// Checks the court backdrop setting: its default, how it is saved and
// changed, and how the scene draws and animates each option.

import Foundation
import SpriteKit
import Testing
@testable import PingPongRetro

@MainActor
struct CourtBackgroundTests {
    // MARK: Setting

    @Test func newPlayersStartWithTheSynthwaveGrid() {
        let (state, _) = TestStates.state()
        #expect(state.courtBackground == .synthwaveGrid)
        #expect(GamePreferences().courtBackground == .synthwaveGrid)
    }

    @Test func preferencesFromBeforeTheSettingGetTheDefault() throws {
        let json = Data(#"{"visualTheme":"amberMonitor","maxScore":7}"#.utf8)
        let preferences = try JSONDecoder().decode(GamePreferences.self, from: json)
        #expect(preferences.courtBackground == .synthwaveGrid)
        #expect(preferences.visualTheme == .amberMonitor)
    }

    @Test func anUnknownOptionFromANewerVersionFallsBackToTheDefault() throws {
        let json = Data(#"{"courtBackground":"lavaLamp","maxScore":7}"#.utf8)
        let preferences = try JSONDecoder().decode(GamePreferences.self, from: json)
        #expect(preferences.courtBackground == .synthwaveGrid)
        #expect(preferences.maxScore == 7)
    }

    @Test func theChoiceSurvivesEncoding() throws {
        let preferences = GamePreferences(courtBackground: .starfield)
        let decoded = try JSONDecoder().decode(GamePreferences.self, from: JSONEncoder().encode(preferences))
        #expect(decoded.courtBackground == .starfield)
    }

    @Test func theChoiceIsSavedWithThePreferences() async throws {
        let suite = UUID().uuidString
        let (first, defaults) = TestStates.state(suite: suite)
        first.courtBackground = .crtScreen

        try await Task.sleep(for: .milliseconds(700))
        let second = GameState(defaults: defaults, syncsToCloud: false)

        #expect(second.courtBackground == .crtScreen)
        defaults.removePersistentDomain(forName: suite)
    }

    @Test func aChangeFromAnotherDeviceIsApplied() {
        let (state, _) = TestStates.state()
        state.applyCloudChange(preferences: GamePreferences(courtBackground: .courtMarkings), progress: nil)
        #expect(state.courtBackground == .courtMarkings)
    }

    @Test func aControllerStepsThroughEveryOption() {
        let (state, _) = TestStates.state()
        #expect(OptionsGamepadControl.items(for: state).prefix(2) == [.theme, .courtBackground])

        state.courtBackground = CourtBackground.allCases.last ?? .starfield
        OptionsGamepadControl.activate(.courtBackground, in: state)
        #expect(state.courtBackground == CourtBackground.allCases.first)

        OptionsGamepadControl.adjust(.courtBackground, by: -1, in: state)
        #expect(state.courtBackground == CourtBackground.allCases.first)
        OptionsGamepadControl.adjust(.courtBackground, by: 1, in: state)
        #expect(state.courtBackground == CourtBackground.allCases[1])
    }

    @Test func everyOptionHasANameAndAnExplanation() {
        for background in CourtBackground.allCases {
            #expect(!background.title.isEmpty)
            #expect(!background.detail.isEmpty)
        }
        #expect(Set(CourtBackground.allCases.map(\.title)).count == CourtBackground.allCases.count)
    }

    @Test func onlyTheGridAndTheStarsDriftOnTheirOwn() {
        let drifting = CourtBackground.allCases.filter(\.drifts)
        #expect(drifting == [.synthwaveGrid, .starfield])
    }

    // MARK: Synthwave floor

    @Test func floorLinesStayBetweenTheHorizonAndTheBottomEdge() {
        for time in stride(from: 0.0, through: 8.0, by: 0.37) {
            for index in 0 ..< SynthwaveFloor.crossLineCount {
                let progress = SynthwaveFloor.progress(ofLine: index, at: time)
                #expect(progress >= 0 && progress < 1)
                let depth = SynthwaveFloor.depth(forProgress: progress)
                #expect(depth >= 0 && depth < 1)
            }
        }
    }

    @Test func floorLinesComeCloserAndBrighterOverTime() {
        let early = SynthwaveFloor.progress(ofLine: 3, at: 0)
        let later = SynthwaveFloor.progress(ofLine: 3, at: 1)
        #expect(later > early)
        #expect(SynthwaveFloor.opacity(forProgress: later) > SynthwaveFloor.opacity(forProgress: early))
        #expect(SynthwaveFloor.opacity(forProgress: 1) <= SynthwaveFloor.opacityRange.upperBound)
    }

    @Test func floorLinesBunchUpNearTheHorizon() {
        let nearHorizon = SynthwaveFloor.depth(forProgress: 0.2) - SynthwaveFloor.depth(forProgress: 0.1)
        let nearPlayer = SynthwaveFloor.depth(forProgress: 0.9) - SynthwaveFloor.depth(forProgress: 0.8)
        #expect(nearHorizon < nearPlayer)
    }

    @Test func aFullCycleLooksTheSameAsTheStart() {
        let cycle = 1 / SynthwaveFloor.glideSpeed
        for index in 1 ..< SynthwaveFloor.crossLineCount {
            let start = SynthwaveFloor.progress(ofLine: index, at: 0)
            let afterCycle = SynthwaveFloor.progress(ofLine: index - 1, at: cycle - 0.000_001)
            #expect(abs(start - afterCycle) < 0.001)
        }
    }

    // MARK: Scene

    /// The scene holds the state weakly, so each test keeps it alive and
    /// checks that it still is at the end.
    private func makeScene(background: CourtBackground) -> (scene: PongScene, state: GameState) {
        let (state, _) = TestStates.state()
        state.isSoundEnabled = false
        state.courtBackground = background
        let scene = PongScene(gameState: state)
        scene.size = CGSize(width: 852, height: 393)
        scene.didMove(to: SKView(frame: CGRect(origin: .zero, size: scene.size)))
        state.completeLoading()
        state.startMatch(mode: .onePlayer)
        scene.update(10)
        return (scene, state)
    }

    @Test func thePlainBackdropDrawsNothing() {
        let (scene, state) = makeScene(background: .plain)
        #expect(scene.courtBackgroundNodes.layer.children.isEmpty)
        #expect(scene.gameState === state)
    }

    @Test func everyOtherBackdropDrawsBehindTheCenterLine() {
        for background in CourtBackground.allCases where background != .plain {
            let (scene, state) = makeScene(background: background)
            #expect(!scene.courtBackgroundNodes.layer.children.isEmpty, "\(background)")
            #expect(scene.courtBackgroundNodes.layer.zPosition < scene.centerLineContainer.zPosition)
            #expect(scene.courtBackgroundNodes.layer.zPosition > scene.sceneBackground.zPosition)
            #expect(scene.gameState === state)
        }
    }

    @Test func switchingTheOptionRebuildsTheBackdrop() {
        let (scene, state) = makeScene(background: .synthwaveGrid)
        #expect(scene.courtBackgroundNodes.floorLines.count == SynthwaveFloor.crossLineCount)

        state.courtBackground = .starfield
        scene.update(10.1)
        #expect(scene.courtBackgroundNodes.floorLines.isEmpty)
        #expect(scene.courtBackgroundNodes.stars.count == CourtBackgroundBuilder.starCount)
    }

    @Test func theGridGlidesDuringPlay() {
        let (scene, state) = makeScene(background: .synthwaveGrid)
        let before = scene.courtBackgroundNodes.floorLines.map(\.position.y)
        scene.update(10.5)
        #expect(scene.courtBackgroundNodes.floorLines.map(\.position.y) != before)
        #expect(scene.gameState === state)
    }

    @Test func reduceMotionHoldsTheGridStill() {
        let (scene, state) = makeScene(background: .synthwaveGrid)
        scene.reducesMotion = true
        let before = scene.courtBackgroundNodes.floorLines.map(\.position.y)
        scene.update(10.5)
        #expect(scene.courtBackgroundNodes.floorLines.map(\.position.y) == before)
        #expect(scene.gameState === state)
    }

    @Test func theGridStandsStillWhilePaused() {
        let (scene, state) = makeScene(background: .synthwaveGrid)
        state.pauseGame()
        let before = scene.courtBackgroundNodes.floorLines.map(\.position.y)
        scene.update(10.5)
        #expect(scene.courtBackgroundNodes.floorLines.map(\.position.y) == before)
    }

    @Test func reduceMotionHoldsTheStarsStill() {
        let (scene, state) = makeScene(background: .starfield)
        scene.reducesMotion = true
        let before = scene.courtBackgroundNodes.stars.map(\.node.position)
        scene.update(10.5)
        #expect(scene.courtBackgroundNodes.stars.map(\.node.position) == before)
        #expect(scene.gameState === state)
    }

    @Test func starsStayOnTheCourt() {
        let (scene, state) = makeScene(background: .starfield)
        for frame in 1 ... 600 {
            scene.updateCourtBackground(deltaTime: 0.05 * Double(frame % 2 + 1))
        }
        for star in scene.courtBackgroundNodes.stars {
            #expect(star.node.position.x >= scene.frame.minX && star.node.position.x <= scene.frame.maxX)
        }
        #expect(scene.gameState === state)
    }

    @Test func aPaddleHitSendsARippleOnlyWithTheReactiveBackdrop() {
        let (reactive, state) = makeScene(background: .reactiveGlow)
        let before = reactive.courtBackgroundNodes.layer.children.count
        reactive.addCourtBackgroundRipple(at: .zero, color: .cyan)
        #expect(reactive.courtBackgroundNodes.layer.children.count == before + 1)

        reactive.reducesMotion = true
        reactive.addCourtBackgroundRipple(at: .zero, color: .cyan)
        #expect(reactive.courtBackgroundNodes.layer.children.count == before + 1)

        let (grid, gridState) = makeScene(background: .synthwaveGrid)
        let gridBefore = grid.courtBackgroundNodes.layer.children.count
        grid.addCourtBackgroundRipple(at: .zero, color: .cyan)
        #expect(grid.courtBackgroundNodes.layer.children.count == gridBefore)
        #expect(reactive.gameState === state)
        #expect(grid.gameState === gridState)
    }

    @Test func theReactiveGlowLightsTheEndTheBallFliesToward() {
        let (scene, state) = makeScene(background: .reactiveGlow)
        scene.serveHoldRemaining = 0
        scene.ballVelocity = CGVector(dx: 300, dy: 0)
        scene.rallyHitCount = 6
        for _ in 1 ... 60 {
            scene.updateCourtBackground(deltaTime: 1.0 / 60)
        }
        let glows = scene.courtBackgroundNodes.edgeGlows
        #expect(glows.count == 2)
        #expect(glows[1].alpha > glows[0].alpha)
        #expect(glows[1].alpha <= 0.16)
        #expect(scene.gameState === state)
    }
}
