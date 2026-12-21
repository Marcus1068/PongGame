// EndlessRunResult.swift
//
// How an Endless run went, for the result screen.

import Foundation

/// The returns of a finished Endless run compared with the record before it.
struct EndlessRunResult: Equatable {
    /// Balls the player returned before missing.
    let returns: Int
    /// The record before this run.
    let previousBest: Int

    /// Whether this run set a new record.
    var isNewRecord: Bool { returns > previousBest }
}
