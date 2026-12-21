// GameAnnouncement.swift
//
// A spoken update about the match for VoiceOver, such as the score after a
// point. Each announcement is unique, so the same text said twice in a row
// still reaches the screen reader.

import Foundation

/// One message for VoiceOver to speak about the running match.
struct GameAnnouncement: Equatable, Identifiable {
    let id = UUID()
    let text: String
}
