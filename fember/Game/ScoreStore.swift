//
//  ScoreStore.swift
//  fember
//

import Foundation

/// Remembers the longest sequence the player has recalled, per mode.
struct ScoreStore {

  private let defaults: UserDefaults

  init(defaults: UserDefaults = .standard) {
    self.defaults = defaults
  }

  /// The `UserDefaults` key for a mode. Views use it with `@AppStorage` so they update live.
  static func key(for mode: GameMode) -> String {
    "bestSpan.\(mode.rawValue)"
  }

  /// The `UserDefaults` key for a best streak. Streaks are kept per mode and per length,
  /// because five in a row at three digits is a very different feat from five in a row at twelve.
  static func streakKey(for mode: GameMode, length: Int) -> String {
    "bestStreak.\(mode.rawValue).\(length)"
  }

  /// The longest streak of right answers at a length in a mode, or 0 if there isn't one yet.
  func bestStreak(for mode: GameMode, length: Int) -> Int {
    defaults.integer(forKey: Self.streakKey(for: mode, length: length))
  }

  /// Stores `streak` if it beats the current best for that mode and length. Returns whether it did.
  @discardableResult
  func recordStreak(_ streak: Int, for mode: GameMode, length: Int) -> Bool {
    guard streak > bestStreak(for: mode, length: length) else { return false }
    defaults.set(streak, forKey: Self.streakKey(for: mode, length: length))
    return true
  }

  /// The best span for a mode, or 0 if the player hasn't scored yet.
  func best(for mode: GameMode) -> Int {
    defaults.integer(forKey: Self.key(for: mode))
  }

  /// Stores `span` if it beats the current best. Returns whether it did.
  @discardableResult
  func record(span: Int, for mode: GameMode) -> Bool {
    guard span > best(for: mode) else { return false }
    defaults.set(span, forKey: Self.key(for: mode))
    return true
  }
}
