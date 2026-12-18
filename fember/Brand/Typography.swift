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
/// SwiftUI quietly uses the system font instead.
enum Typeface {

  /// Space Grotesk SemiBold.
  /// - Parameter style: Pass a text style to scale with Dynamic Type; leave it `nil` for a fixed size.
  static func semibold(_ size: CGFloat, relativeTo style: Font.TextStyle? = nil) -> Font {
    font("SpaceGrotesk-SemiBold", size: size, relativeTo: style)
  }

  /// Space Grotesk Bold.
  /// - Parameter style: Pass a text style to scale with Dynamic Type; leave it `nil` for a fixed size.
  static func bold(_ size: CGFloat, relativeTo style: Font.TextStyle? = nil) -> Font {
    font("SpaceGrotesk-Bold", size: size, relativeTo: style)
  }

  private static func font(_ name: String, size: CGFloat, relativeTo style: Font.TextStyle?) -> Font {
    if let style {
      return .custom(name, size: size, relativeTo: style)
    }
    return .custom(name, fixedSize: size)
  }
}
