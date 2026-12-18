//
//  ButtonStyles.swift
//  fember
//

import SwiftUI

/// The main call to action: amber, with night-blue text.
struct PrimaryButtonStyle: ButtonStyle {

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .font(Typeface.semibold(20, relativeTo: .title3))
      .foregroundStyle(Theme.night)
      .frame(maxWidth: .infinity, minHeight: 54)
      .background(Theme.accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
      .opacity(configuration.isPressed ? 0.8 : 1)
  }
}

/// A quieter action that sits beside a primary one.
struct SecondaryButtonStyle: ButtonStyle {

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .font(Typeface.semibold(20, relativeTo: .title3))
      .foregroundStyle(Theme.text)
      .frame(maxWidth: .infinity, minHeight: 54)
      .background(Theme.surface, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
      .opacity(configuration.isPressed ? 0.8 : 1)
  }
}

/// A key on the number pad. It fills whatever width the pad gives it.
struct KeyButtonStyle: ButtonStyle {

  static let height: CGFloat = 60

  func makeBody(configuration: Configuration) -> some View {
    configuration.label
      .foregroundStyle(Theme.text)
      .frame(maxWidth: .infinity, minHeight: Self.height)
      .background(
        configuration.isPressed ? Theme.hazeDeep : Theme.surface,
        in: RoundedRectangle(cornerRadius: 14, style: .continuous)
      )
  }
}
