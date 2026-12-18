//
//  PlayStyle.swift
//  fember
//

import Foundation

/// Whether rounds keep getting longer, or stay at one length.
///
/// This is separate from `GameMode`, which is about how the digits are shown.
/// Either style can be played with either mode.
enum PlayStyle: String, CaseIterable, Identifiable, Sendable {

  /// Starts short and adds a digit after every correct answer.
  /// Missing twice at the same length ends the game.
  case climbing

  /// Every round has the same number of digits, and the game never ends.
  /// Good for practising one length for as long as you like.
  case fixedLength

  var id: String { rawValue }

  var title: String {
    switch self {
    case .climbing: return "Climb"
    case .fixedLength: return "Fixed length"
    }
  }

  var summary: String {
    switch self {
    case .climbing: return "Each correct answer adds a digit. Two misses at the same length end the game."
    case .fixedLength: return "Every round has the same number of digits. Practise for as long as you like."
    }
  }
}
