//
//  GameSettings.swift
//  fember
//

import Foundation

/// Everything the player can configure before a game starts.
struct GameSettings: Equatable, Sendable {

  var mode: GameMode = .sequence

  /// How many digits the first round has.
  var startingLength: Int = 2

  /// How long each digit is on screen, in seconds.
  ///
  /// In `.sequence` mode this is how long every digit shows for. In `.flash` mode the
  /// whole number stays up for this long per digit, so both modes give the same
  /// total viewing time.
  var secondsPerDigit: Double = 0.8

  /// Tries allowed at each length before the game ends.
  var attemptsPerLength: Int = 2

  /// The blank pause between digits in `.sequence` mode, so repeated digits are distinguishable.
  var gapDuration: Duration { .milliseconds(250) }

  /// How long one digit stays on screen in `.sequence` mode.
  var digitDuration: Duration { .seconds(secondsPerDigit) }

  /// How long the whole number stays on screen in `.flash` mode.
  func flashDuration(forLength length: Int) -> Duration {
    .seconds(secondsPerDigit * Double(max(length, 1)))
  }
}
