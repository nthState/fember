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
