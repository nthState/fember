//
//  DigitViews.swift
//  fember
//

import SwiftUI

/// Sizes a run of digits so it fits across a phone screen.
enum DigitFont {

  /// How wide each digit's cell is, as a fraction of the point size.
  ///
  /// Space Grotesk's digits are proportional (a 1 is much narrower than a 0), so every
  /// character is centred in a cell this wide instead. The widest digit is about 0.65 em,
  /// so this leaves a little air between neighbours.
  static let cellWidth: CGFloat = 0.7

  /// - Parameters:
  ///   - count: How many characters need to fit on one line.
  ///   - maximum: The largest size to use when there is plenty of room.
  static func size(forDigitCount count: Int, maximum: CGFloat) -> CGFloat {
    let usableWidth: CGFloat = 340
    let fitted = usableWidth / (cellWidth * CGFloat(max(count, 1)))
    return min(maximum, max(fitted, 20))
  }
}

/// One character in a fixed-width cell, so rows of digits keep an even rhythm
/// and the answer row doesn't shift as digits replace placeholders.
private struct DigitCell: View {

  let character: Character
  let size: CGFloat

  var body: some View {
    Text(String(character))
      .font(Typeface.semibold(size))
      .lineLimit(1)
      .fixedSize()
      .frame(width: size * DigitFont.cellWidth)
  }
}

/// The big digit (or whole number) the player has to remember. Blank between digits.
struct DigitDisplay: View {

  let text: String?

  var body: some View {
    HStack(spacing: 0) {
      ForEach(Array((text ?? "").enumerated()), id: \.offset) { _, character in
        DigitCell(character: character, size: size)
      }
    }
    .frame(maxWidth: .infinity, minHeight: 140)
    .accessibilityElement(children: .ignore)
    .accessibilityLabel(text ?? "")
  }

  private var size: CGFloat {
    DigitFont.size(forDigitCount: text?.count ?? 1, maximum: 120)
  }
}

/// What the player has typed so far, with a dot for each digit still to come.
struct AnswerView: View {

  let answer: String
  let length: Int

  var body: some View {
    HStack(spacing: 0) {
      ForEach(0..<length, id: \.self) { index in
        DigitCell(character: character(at: index), size: size)
          .opacity(index < answer.count ? 1 : 0.4)
      }
    }
    .accessibilityElement(children: .ignore)
    .accessibilityLabel("\(answer.count) of \(length) digits entered")
  }

  private var size: CGFloat {
    DigitFont.size(forDigitCount: length, maximum: 56)
  }

  private func character(at index: Int) -> Character {
    let typed = Array(answer)
    return index < typed.count ? typed[index] : "•"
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
    HStack(spacing: 0) {
      ForEach(items.indices, id: \.self) { index in
        DigitCell(character: items[index].character, size: size)
          .foregroundStyle(items[index].colour)
      }
    }
  }

  private var size: CGFloat {
    DigitFont.size(forDigitCount: items.count, maximum: 40)
  }
}
