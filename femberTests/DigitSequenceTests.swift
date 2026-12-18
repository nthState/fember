//
//  DigitSequenceTests.swift
//  femberTests
//

import XCTest
@testable import fember

/// A small deterministic generator so random sequences are repeatable in tests.
struct SplitMix64: RandomNumberGenerator {
  private var state: UInt64

  init(seed: UInt64) {
    state = seed
  }

  mutating func next() -> UInt64 {
    state &+= 0x9E37_79B9_7F4A_7C15
    var z = state
    z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
    z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
    return z ^ (z >> 31)
  }
}

final class DigitSequenceTests: XCTestCase {

  func testTextKeepsLeadingZerosAndRepeats() {
    let sequence = DigitSequence(digits: [0, 0, 0, 0, 0, 0, 0, 1])
    XCTAssertEqual(sequence.text, "00000001")
    XCTAssertEqual(sequence.count, 8)
  }

  func testMatchesNeedsTheExactDigitsInOrder() {
    let sequence = DigitSequence(digits: [7, 4, 8])
    XCTAssertTrue(sequence.matches("748"))
    XCTAssertFalse(sequence.matches("784"))
    XCTAssertFalse(sequence.matches("74"))
    XCTAssertFalse(sequence.matches("7480"))
    XCTAssertFalse(sequence.matches(""))
  }

  func testLeadingZerosAreNotTreatedAsANumber() {
    let sequence = DigitSequence(digits: [0, 0, 1])
    XCTAssertTrue(sequence.matches("001"))
    XCTAssertFalse(sequence.matches("1"))
  }

  func testRandomHasTheRequestedLengthAndOnlyDigits() {
    for length in [0, 1, 2, 8, 20] {
      let sequence = DigitSequence.random(length: length)
      XCTAssertEqual(sequence.count, length)
      XCTAssertTrue(sequence.digits.allSatisfy { (0...9).contains($0) })
    }
  }

  func testRandomIgnoresNegativeLengths() {
    XCTAssertEqual(DigitSequence.random(length: -3).count, 0)
  }

  func testRandomIsRepeatableWithTheSameSeed() {
    var first = SplitMix64(seed: 42)
    var second = SplitMix64(seed: 42)
    XCTAssertEqual(
      DigitSequence.random(length: 12, using: &first),
      DigitSequence.random(length: 12, using: &second)
    )
  }

  func testRandomCanRepeatTheSameDigitNextToItself() {
    // With 200 digits, a sequence with no neighbouring repeats is vanishingly unlikely.
    var generator = SplitMix64(seed: 1)
    let digits = DigitSequence.random(length: 200, using: &generator).digits
    let hasRepeat = zip(digits, digits.dropFirst()).contains { $0 == $1 }
    XCTAssertTrue(hasRepeat)
  }

  func testCompareFlagsEachPosition() {
    let sequence = DigitSequence(digits: [7, 4, 8])
    let result = sequence.compare(with: "758")
    XCTAssertEqual(result.map(\.isCorrect), [true, false, true])
    XCTAssertEqual(result.map(\.expected), ["7", "4", "8"])
    XCTAssertEqual(result.map(\.entered), ["7", "5", "8"])
  }

  func testCompareTreatsMissingDigitsAsIncorrect() {
    let sequence = DigitSequence(digits: [1, 2, 3])
    let result = sequence.compare(with: "12")
    XCTAssertEqual(result.map(\.isCorrect), [true, true, false])
    XCTAssertNil(result[2].entered)
  }
}
