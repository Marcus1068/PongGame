// Copyright 2026 Marcus Deuß
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

//
//  PongGameApp.swift
//  PongGame
//
//  Created by Marcus Deuß on 25.02.26.
//  App entry point for PingPong Retro.
//  This file only creates the main app scene and hands off all UI and state
//  coordination to `ContentView`.
//

import SwiftUI
#if os(iOS)
import AVFoundation
#endif

/// The `@main` app type that installs `ContentView` as the root window content.
@main
struct PongGameApp: App {
    init() {
        #if os(iOS)
        // Game sounds are a nice extra, not the point: mix them with whatever
        // the player is already listening to and respect the Silent switch,
        // instead of the default category that stops other apps' audio.
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        #endif
        OnboardingTips.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                // The arcade look is dark by design, so system controls,
                // sheets and the window stay dark whatever the device uses.
                .preferredColorScheme(.dark)
        }
    }
}
