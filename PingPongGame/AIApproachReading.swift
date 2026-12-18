// AIApproachReading.swift
//
// How well the computer judges a ball coming its way when it has moved
// toward the net. It sets apart the difficulty levels with free movement on.

/// What the computer does about its position across the court while the
/// ball comes toward it.
enum AIApproachReading {
    /// Stays where it is, so a fast or steep ball can catch it too far forward.
    case holds
    /// Backs off further the steeper the ball comes in, without working out
    /// where it will arrive.
    case retreatsWhenSteep
    /// Works out where the ball will arrive, walls included, and keeps only as
    /// far forward as it can still reach that point from.
    case checksReach
}
