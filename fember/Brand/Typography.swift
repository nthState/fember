//
//  Typography.swift
//  fember
//

import SwiftUI

/// Space Grotesk, the Fember typeface (SIL Open Font License; see `Fonts/OFL.txt`).
///
/// It is used for display text: the name, the digits, headlines and buttons. Settings and
/// explanatory text stay in the system font so the forms feel native.
///
/// The faces are listed under `UIAppFonts` in Info.plist. If one ever fails to load,
/// SwiftUI quietly uses the system font instead, which is why `TypefaceTests` checks them.
enum Typeface {

  /// The bundled faces. Each raw value is the font's PostScript name, which is also its file name.
  enum Face: String, CaseIterable {
    case semibold = "SpaceGrotesk-SemiBold"
    case bold = "SpaceGrotesk-Bold"

    /// The font file in the app bundle, and the entry in `UIAppFonts`.
    var fileName: String { "\(rawValue).ttf" }
  }

  /// Space Grotesk SemiBold.
  /// - Parameter style: Pass a text style to scale with Dynamic Type; leave it `nil` for a fixed size.
  static func semibold(_ size: CGFloat, relativeTo style: Font.TextStyle? = nil) -> Font {
    font(.semibold, size: size, relativeTo: style)
  }

  /// Space Grotesk Bold.
  /// - Parameter style: Pass a text style to scale with Dynamic Type; leave it `nil` for a fixed size.
  static func bold(_ size: CGFloat, relativeTo style: Font.TextStyle? = nil) -> Font {
    font(.bold, size: size, relativeTo: style)
  }

  private static func font(_ face: Face, size: CGFloat, relativeTo style: Font.TextStyle?) -> Font {
    if let style {
      return .custom(face.rawValue, size: size, relativeTo: style)
    }
    return .custom(face.rawValue, fixedSize: size)
  }
}
