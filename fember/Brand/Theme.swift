//
//  Theme.swift
//  fember
//

import SwiftUI

extension Color {

  /// A colour from a 24-bit sRGB hex value, for example `Color(hex: 0xFFB547)`.
  init(hex: UInt32) {
    self.init(
      .sRGB,
      red: Double((hex >> 16) & 0xFF) / 255,
      green: Double((hex >> 8) & 0xFF) / 255,
      blue: Double(hex & 0xFF) / 255,
      opacity: 1
    )
  }
}

/// The "Dusk" palette: a deep blue evening, a soft blue elephant, and one warm amber light.
///
/// The app is dark only, so these are fixed colours rather than light/dark pairs.
enum Theme {

  // MARK: Palette

  /// The deepest blue. Screen backgrounds, and text that sits on amber.
  static let night = Color(hex: 0x141B2D)
  /// A step up from night. Cards, rows and keys.
  static let dusk = Color(hex: 0x1F2942)
  /// The elephant's skin.
  static let haze = Color(hex: 0x8FA3D1)
  /// The elephant's ears.
  static let hazeDark = Color(hex: 0x6C80B0)
  /// The inside of the ears, and a pressed key.
  static let hazeDeep = Color(hex: 0x566A9C)
  /// Primary text, and the tusks.
  static let moon = Color(hex: 0xEEF1F8)
  /// The one warm colour: buttons, highlights, near misses.
  static let amber = Color(hex: 0xFFB547)
  /// Right answers.
  static let teal = Color(hex: 0x4FD1C5)

  // MARK: Roles

  static let ground = night
  static let surface = dusk
  static let text = moon
  static let accent = amber
  static let success = teal
}
