//
//  GameMode.swift
//  fember
//

import Foundation

/// How the digits are presented to the player.
enum GameMode: String, CaseIterable, Identifiable, Sendable {

  /// Digits appear one at a time, each replacing the last.
  case sequence

  /// The whole number appears at once and then vanishes.
  case flash

  var id: String { rawValue }

  var title: String {
    switch self {
    case .sequence: return "One by one"
    case .flash: return "All at once"
    }
  }

  var summary: String {
    switch self {
    case .sequence: return "Digits appear one after another. Remember them in order."
    case .flash: return "The whole number appears at once, then vanishes."
    }
  }
}
