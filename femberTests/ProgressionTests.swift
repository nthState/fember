//
//  ProgressionTests.swift
//  femberTests
//

import XCTest
@testable import fember

final class ProgressionTests: XCTestCase {

  func testStartsAtTheRequestedLength() {
    let progression = Progression(startingLength: 3)
    XCTAssertEqual(progression.length, 3)
    XCTAssertEqual(progression.attempt, 1)
    XCTAssertFalse(progression.isFinished)
  }

  func testStartingLengthIsClamped() {
    XCTAssertEqual(Progression(startingLength: 0).length, 1)
    XCTAssertEqual(Progression(startingLength: 99).length, Progression.maximumLength)
  }

  func testCorrectAnswerAdvancesOneDigit() {
    var progression = Progression(startingLength: 2)
    XCTAssertEqual(progression.record(correct: true), .advanced(toLength: 3))
    XCTAssertEqual(progression.length, 3)
    XCTAssertEqual(progression.longestCorrect, 2)
  }

  func testFirstMissAllowsARetryAtTheSameLength() {
    var progression = Progression(startingLength: 4, attemptsPerLength: 2)
    XCTAssertEqual(progression.record(correct: false), .retry(attemptsLeft: 1))
    XCTAssertEqual(progression.length, 4)
    XCTAssertEqual(progression.attempt, 2)
  }

  func testSecondMissEndsTheGameWithTheLongestCorrectLength() {
    var progression = Progression(startingLength: 2)
    progression.record(correct: true)  // 2 right, now at 3
    progression.record(correct: true)  // 3 right, now at 4
    progression.record(correct: false)
    XCTAssertEqual(progression.record(correct: false), .finished(span: 3))
    XCTAssertTrue(progression.isFinished)
  }

  func testMissesAreForgivenOnceTheLengthIsPassed() {
    var progression = Progression(startingLength: 2, attemptsPerLength: 2)
    progression.record(correct: false)  // one miss at 2
    progression.record(correct: true)   // passes 2, now at 3
    XCTAssertEqual(progression.attempt, 1)
    XCTAssertEqual(progression.record(correct: false), .retry(attemptsLeft: 1))
  }

  func testFailingTheFirstLengthScoresZero() {
    var progression = Progression(startingLength: 2)
    progression.record(correct: false)
    XCTAssertEqual(progression.record(correct: false), .finished(span: 0))
  }

  func testReachingTheMaximumLengthFinishesTheGame() {
    var progression = Progression(startingLength: Progression.maximumLength)
    XCTAssertEqual(progression.record(correct: true), .finished(span: Progression.maximumLength))
    XCTAssertTrue(progression.isFinished)
  }

  func testRecordingAfterTheEndChangesNothing() {
    var progression = Progression(startingLength: 2, attemptsPerLength: 1)
    progression.record(correct: false)
    let before = progression
    XCTAssertEqual(progression.record(correct: true), .finished(span: 0))
    XCTAssertEqual(progression, before)
  }

  // MARK: Fixed length

  func testFixedLengthNeverAdvancesOrEnds() {
    var progression = Progression(startingLength: 5, style: .fixedLength)
    XCTAssertEqual(progression.record(correct: true), .repeated)
    for _ in 0..<5 {
      XCTAssertEqual(progression.record(correct: false), .repeated)
    }
    XCTAssertEqual(progression.length, 5)
    XCTAssertFalse(progression.isFinished)
  }

  func testFixedLengthKeepsATally() {
    var progression = Progression(startingLength: 4, style: .fixedLength)
    progression.record(correct: true)
    progression.record(correct: false)
    progression.record(correct: true)
    XCTAssertEqual(progression.roundsPlayed, 3)
    XCTAssertEqual(progression.correctCount, 2)
  }

  func testFixedLengthAtTheMaximumDoesNotEnd() {
    var progression = Progression(startingLength: Progression.maximumLength, style: .fixedLength)
    XCTAssertEqual(progression.record(correct: true), .repeated)
    XCTAssertFalse(progression.isFinished)
    XCTAssertEqual(progression.length, Progression.maximumLength)
  }

  func testStreakCountsAnswersRightInARow() {
    var progression = Progression(startingLength: 3, style: .fixedLength)
    progression.record(correct: true)
    progression.record(correct: true)
    XCTAssertEqual(progression.currentStreak, 2)

    progression.record(correct: false)
    XCTAssertEqual(progression.currentStreak, 0)

    progression.record(correct: true)
    XCTAssertEqual(progression.currentStreak, 1)
    XCTAssertEqual(progression.longestStreak, 2)
  }

  func testClimbingAlsoKeepsATally() {
    var progression = Progression(startingLength: 2)
    progression.record(correct: true)
    progression.record(correct: false)
    XCTAssertEqual(progression.roundsPlayed, 2)
    XCTAssertEqual(progression.correctCount, 1)
  }

  func testASingleAttemptPerLengthEndsOnTheFirstMiss() {
    var progression = Progression(startingLength: 2, attemptsPerLength: 1)
    XCTAssertEqual(progression.record(correct: false), .finished(span: 0))
  }
}
