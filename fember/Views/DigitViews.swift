//
//  DigitViews.swift
//  fember
//

import SwiftUI

/// Picks a font size so a run of monospaced digits fits across a phone screen.
enum DigitFont {

  /// - Parameters:
  ///   - count: How many characters need to fit on one line.
  ///   - maximum: The largest size to use when there is plenty of room.
  static func size(forDigitCount count: Int, maximum: CGFloat) -> CGFloat {
    let usableWidth: CGFloat = 340
    let glyphWidth: CGFloat = 0.62  // a monospaced glyph's width as a fraction of its point size
    let fitted = usableWidth / (glyphWidth * CGFloat(max(count, 1)))
    return min(maximum, max(fitted, 20))
  }
}

/// The big digit (or whole number) the player has to remember. Blank between digits.
struct DigitDisplay: View {

  let text: String?

  var body: some View {
    Text(text ?? " ")
      .font(
        .system(
          size: DigitFont.size(forDigitCount: text?.count ?? 1, maximum: 120),
          weight: .semibold,
          design: .monospaced
        )
      )
      .lineLimit(1)
      .minimumScaleFactor(0.5)
      .frame(maxWidth: .infinity, minHeight: 140)
      .accessibilityLabel(text ?? "")
  }
}

/// What the player has typed so far, with a dot for each digit still to come.
struct AnswerView: View {

  let answer: String
  let length: Int

  var body: some View {
    Text(display)
      .font(
        .system(
          size: DigitFont.size(forDigitCount: length, maximum: 56),
          weight: .semibold,
          design: .monospaced
        )
      )
      .kerning(4)
      .lineLimit(1)
      .minimumScaleFactor(0.5)
      .accessibilityLabel("\(answer.count) of \(length) digits entered")
  }

  private var display: String {
    let typed = Array(answer)
    return (0..<length)
      .map { index in index < typed.count ? String(typed[index]) : "•" }
      .joined()
  }
}

/// A row of individually coloured digits, used to show right and wrong answers.
struct DigitRow: View {

  struct Item {
    let character: Character
    let colour: Color
  }

  let items: [Item]

  var body: some View {
    HStack(spacing: 2) {
      ForEach(items.indices, id: \.self) { index in
        Text(String(items[index].character))
          .foregroundStyle(items[index].colour)
      }
    }
    .font(
      .system(
        size: DigitFont.size(forDigitCount: items.count, maximum: 40),
        weight: .semibold,
        design: .monospaced
      )
    )
  }
}
