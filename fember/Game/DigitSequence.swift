//
//  DigitSequence.swift
//  fember
//

import Foundation

/// A run of decimal digits that the player has to remember.
///
/// Digits are stored individually and compared as text, so leading zeros
/// survive: "0001" is not the same answer as "1".
struct DigitSequence: Equatable, Sendable {

  /// One position of the player's answer compared with the target.
  struct Comparison: Equatable, Sendable {
    let expected: Character

    /// What the player typed at this position, or `nil` if they typed nothing.
    let entered: Character?

    var isCorrect: Bool { entered == expected }
  }

  let digits: [Int]

  init(digits: [Int]) {
    precondition(digits.allSatisfy { (0...9).contains($0) }, "Digits must be between 0 and 9")
    self.digits = digits
  }

  var count: Int { digits.count }

  /// The digits as text, e.g. "00000001".
  var text: String {
    digits.map { String($0) }.joined()
  }

  /// Whether `answer` is exactly this sequence.
  func matches(_ answer: String) -> Bool {
    answer == text
  }

  /// Compares each position of `answer` with this sequence.
  func compare(with answer: String) -> [Comparison] {
    let expected = Array(text)
    let entered = Array(answer)
    return expected.indices.map { index in
      Comparison(expected: expected[index], entered: index < entered.count ? entered[index] : nil)
    }
  }

  // MARK: Generation

  /// A random sequence using the system generator. Repeated digits are allowed.
  static func random(length: Int) -> DigitSequence {
    var generator = SystemRandomNumberGenerator()
    return random(length: length, using: &generator)
  }

  /// A random sequence using the supplied generator, so tests can be deterministic.
  static func random<G: RandomNumberGenerator>(length: Int, using generator: inout G) -> DigitSequence {
    var digits: [Int] = []
    let count = max(length, 0)
    digits.reserveCapacity(count)
    for _ in 0..<count {
      digits.append(Int.random(in: 0...9, using: &generator))
    }
    return DigitSequence(digits: digits)
  }
}
