//
//  Progression.swift
//  fember
//

import Foundation

/// The rules for how a game gets harder, in the style of a classic digit-span test.
///
/// The player starts at `startingLength` digits. A correct answer moves them up one
/// digit. A wrong answer costs one of `attemptsPerLength` tries at that length, and
/// running out of tries ends the game. The score is the longest length answered correctly.
struct Progression: Equatable, Sendable {

  /// The longest sequence the game will ever ask for.
  static let maximumLength = 20

  enum Outcome: Equatable, Sendable {
    /// Correct: the next round is this many digits long.
    case advanced(toLength: Int)
    /// Wrong, but the player may try this length again.
    case retry(attemptsLeft: Int)
    /// The game is over. `span` is the longest length answered correctly (0 if none).
    case finished(span: Int)
  }

  let attemptsPerLength: Int

  /// The length of the sequence for the current round.
  private(set) var length: Int

  /// Failed attempts at the current length.
  private(set) var failures = 0

  /// The longest length answered correctly so far (0 if none).
  private(set) var longestCorrect = 0

  private(set) var isFinished = false

  init(startingLength: Int = 2, attemptsPerLength: Int = 2) {
    self.length = min(max(startingLength, 1), Self.maximumLength)
    self.attemptsPerLength = max(attemptsPerLength, 1)
  }

  /// The attempt number at the current length, starting from 1.
  var attempt: Int { failures + 1 }

  /// Records the result of a round and says what happens next.
  @discardableResult
  mutating func record(correct: Bool) -> Outcome {
    if isFinished {
      return .finished(span: longestCorrect)
    }

    if correct {
      longestCorrect = max(longestCorrect, length)
      if length >= Self.maximumLength {
        isFinished = true
        return .finished(span: longestCorrect)
      }
      length += 1
      failures = 0
      return .advanced(toLength: length)
    }

    failures += 1
    if failures >= attemptsPerLength {
      isFinished = true
      return .finished(span: longestCorrect)
    }
    return .retry(attemptsLeft: attemptsPerLength - failures)
  }
}
