//
//  GameSessionTests.swift
//  femberTests
//

import XCTest
@testable import fember

/// Notes what was on screen each time the session "sleeps", so tests can check the presentation order.
@MainActor
private final class ShownRecorder {
  weak var session: GameSession?
  private(set) var values: [String?] = []

  func record() {
    values.append(session?.shown)
  }
}

@MainActor
final class GameSessionTests: XCTestCase {

  // MARK: Helpers

  /// An empty `UserDefaults` that is removed again when the test ends.
  private func freshDefaults() -> UserDefaults {
    let name = "fember.tests.\(UUID().uuidString)"
    addTeardownBlock {
      UserDefaults(suiteName: name)?.removePersistentDomain(forName: name)
    }
    return UserDefaults(suiteName: name)!
  }

  /// A session that uses the given sequences in order and never really sleeps.
  private func makeSession(
    mode: GameMode = .sequence,
    style: PlayStyle = .climbing,
    startingLength: Int = 2,
    sequences: [[Int]],
    defaults: UserDefaults? = nil,
    recorder: ShownRecorder? = nil
  ) -> GameSession {
    var queue = sequences.map { DigitSequence(digits: $0) }
    let session = GameSession(
      settings: GameSettings(
        mode: mode,
        style: style,
        startingLength: startingLength,
        secondsPerDigit: 0.5
      ),
      scores: ScoreStore(defaults: defaults ?? freshDefaults()),
      makeSequence: { _ in queue.removeFirst() },
      pause: { _ in
        if let recorder {
          recorder.record()
        }
      }
    )
    recorder?.session = session
    return session
  }

  /// Lets the session's tasks run until `condition` holds.
  private func waitUntil(
    file: StaticString = #filePath,
    line: UInt = #line,
    _ condition: () -> Bool
  ) async {
    for _ in 0..<1000 {
      if condition() { return }
      await Task.yield()
    }
    XCTFail("Timed out waiting for the session", file: file, line: line)
  }

  private func enter(_ digits: [Int], into session: GameSession) {
    for digit in digits {
      session.enter(digit: digit)
    }
  }

  // MARK: Presentation

  func testSequenceModeShowsOneDigitAtATimeWithBlanksBetween() async {
    let recorder = ShownRecorder()
    let session = makeSession(startingLength: 3, sequences: [[7, 4, 8]], recorder: recorder)

    await session.playRound()

    // One pause for "get ready", then a visible pause and a blank gap for each digit.
    XCTAssertEqual(recorder.values, [nil, "7", nil, "4", nil, "8", nil])
    XCTAssertEqual(session.phase, .answering)
  }

  func testFlashModeShowsTheWholeNumberOnce() async {
    let recorder = ShownRecorder()
    let session = makeSession(
      mode: .flash,
      startingLength: 8,
      sequences: [[0, 0, 0, 0, 0, 0, 0, 1]],
      recorder: recorder
    )

    await session.playRound()

    XCTAssertEqual(recorder.values, [nil, "00000001"])
    XCTAssertNil(session.shown)
    XCTAssertEqual(session.phase, .answering)
  }

  // MARK: Answering

  func testDigitsAreIgnoredBeforeTheAnswerPhase() {
    let session = makeSession(sequences: [[1, 2]])
    session.enter(digit: 5)
    XCTAssertEqual(session.answer, "")
  }

  func testDeleteRemovesTheLastDigit() async {
    let session = makeSession(startingLength: 3, sequences: [[1, 2, 3]])
    await session.playRound()

    session.enter(digit: 1)
    session.enter(digit: 2)
    session.deleteLast()
    XCTAssertEqual(session.answer, "1")

    session.enter(digit: 9)
    XCTAssertEqual(session.answer, "19")
  }

  func testCorrectAnswerMovesUpOneDigitByItself() async {
    let session = makeSession(sequences: [[1, 2], [3, 4, 5]])
    session.start()
    await waitUntil { session.phase == .answering }
    XCTAssertEqual(session.target.text, "12")

    enter([1, 2], into: session)
    guard case .feedback(let feedback) = session.phase else {
      return XCTFail("Expected feedback but the phase is \(session.phase)")
    }
    XCTAssertEqual(feedback.verdict, .correct)
    XCTAssertTrue(feedback.isCorrect)
    XCTAssertNil(feedback.streak, "Climbing games don't keep streaks")

    // The next round starts without any tap.
    await waitUntil { session.phase == .answering }
    XCTAssertEqual(session.length, 3)
    XCTAssertEqual(session.target.text, "345")
    XCTAssertEqual(session.answer, "")
  }

  func testWrongAnswerCostsAnAttemptAndRepeatsTheLength() async {
    let session = makeSession(sequences: [[1, 2], [3, 4]])
    session.start()
    await waitUntil { session.phase == .answering }

    enter([9, 9], into: session)
    guard case .feedback(let feedback) = session.phase else {
      return XCTFail("Expected feedback but the phase is \(session.phase)")
    }
    XCTAssertEqual(feedback.verdict, .incorrect(attemptsLeft: 1))
    XCTAssertEqual(feedback.target, "12")
    XCTAssertEqual(feedback.answer, "99")

    // A wrong answer waits for a tap rather than moving on.
    session.continueAfterFeedback()
    await waitUntil { session.phase == .answering }
    XCTAssertEqual(session.length, 2)
    XCTAssertEqual(session.attempt, 2)
    XCTAssertEqual(session.target.text, "34")
  }

  // MARK: Finishing

  func testGameEndsAfterTwoMissesAndRecordsTheBestSpan() async {
    let defaults = freshDefaults()
    let session = makeSession(
      sequences: [[1, 2], [3, 4, 5], [6, 7, 8]],
      defaults: defaults
    )
    session.start()

    // Get the two-digit round right.
    await waitUntil { session.phase == .answering }
    enter([1, 2], into: session)

    // Miss the three-digit round twice.
    await waitUntil { session.phase == .answering }
    enter([0, 0, 0], into: session)
    session.continueAfterFeedback()

    await waitUntil { session.phase == .answering }
    enter([0, 0, 0], into: session)

    guard case .feedback(let feedback) = session.phase else {
      return XCTFail("Expected feedback but the phase is \(session.phase)")
    }
    XCTAssertEqual(feedback.verdict, .finished(wasCorrect: false))

    session.continueAfterFeedback()
    guard case .finished(let summary) = session.phase else {
      return XCTFail("Expected the game to be finished but the phase is \(session.phase)")
    }
    XCTAssertEqual(summary.span, 2)
    XCTAssertEqual(summary.previousBest, 0)
    XCTAssertTrue(summary.isNewBest)
    XCTAssertEqual(ScoreStore(defaults: defaults).best(for: .sequence), 2)
  }

  func testBestScoreIsSavedEvenIfThePlayerLeavesOnTheLastFeedback() async {
    let defaults = freshDefaults()
    let session = makeSession(
      sequences: [[1, 2], [3, 4, 5], [6, 7, 8]],
      defaults: defaults
    )
    session.start()

    await waitUntil { session.phase == .answering }
    enter([1, 2], into: session)

    await waitUntil { session.phase == .answering }
    enter([0, 0, 0], into: session)
    session.continueAfterFeedback()

    await waitUntil { session.phase == .answering }
    enter([0, 0, 0], into: session)

    // The game is over and the player closes it without tapping "See result".
    guard case .feedback(let feedback) = session.phase else {
      return XCTFail("Expected feedback but the phase is \(session.phase)")
    }
    XCTAssertEqual(feedback.verdict, .finished(wasCorrect: false))
    session.stop()

    XCTAssertEqual(ScoreStore(defaults: defaults).best(for: .sequence), 2)
  }

  // MARK: Fixed length

  func testFixedLengthKeepsTheSameLengthWhateverHappens() async {
    let defaults = freshDefaults()
    let session = makeSession(
      style: .fixedLength,
      startingLength: 3,
      sequences: [[1, 2, 3], [4, 5, 6], [7, 8, 9]],
      defaults: defaults
    )
    session.start()

    // A correct answer moves on by itself, at the same length.
    await waitUntil { session.phase == .answering }
    enter([1, 2, 3], into: session)
    await waitUntil { session.phase == .answering }
    XCTAssertEqual(session.target.text, "456")
    XCTAssertEqual(session.length, 3)

    // A wrong answer waits for a tap, then carries on at the same length.
    enter([0, 0, 0], into: session)
    guard case .feedback(let feedback) = session.phase else {
      return XCTFail("Expected feedback but the phase is \(session.phase)")
    }
    XCTAssertEqual(feedback.verdict, .missed)
    XCTAssertFalse(feedback.isCorrect)

    session.continueAfterFeedback()
    await waitUntil { session.phase == .answering }
    XCTAssertEqual(session.target.text, "789")
    XCTAssertEqual(session.length, 3)
    XCTAssertEqual(session.roundsPlayed, 2)
    XCTAssertEqual(session.correctCount, 1)

    // Fixed-length games don't produce a best score.
    XCTAssertEqual(ScoreStore(defaults: defaults).best(for: .sequence), 0)
  }

  func testFixedLengthTracksAndSavesTheBestStreak() async {
    typealias Change = GameSession.Feedback.StreakChange

    let defaults = freshDefaults()
    let session = makeSession(
      style: .fixedLength,
      startingLength: 3,
      sequences: [[1, 2, 3], [4, 5, 6], [7, 8, 9]],
      defaults: defaults
    )
    session.start()

    // First right answer: a streak of 1, which isn't called a "new best".
    await waitUntil { session.phase == .answering }
    enter([1, 2, 3], into: session)
    guard case .feedback(let first) = session.phase else {
      return XCTFail("Expected feedback but the phase is \(session.phase)")
    }
    XCTAssertEqual(first.streak, Change.extended(to: 1, isNewBest: false))

    // Second in a row beats the saved best.
    await waitUntil { session.phase == .answering }
    enter([4, 5, 6], into: session)
    guard case .feedback(let second) = session.phase else {
      return XCTFail("Expected feedback but the phase is \(session.phase)")
    }
    XCTAssertEqual(second.streak, Change.extended(to: 2, isNewBest: true))
    XCTAssertEqual(session.currentStreak, 2)
    XCTAssertEqual(session.bestStreak, 2)

    // A miss ends the streak but the best stays.
    await waitUntil { session.phase == .answering }
    enter([0, 0, 0], into: session)
    guard case .feedback(let third) = session.phase else {
      return XCTFail("Expected feedback but the phase is \(session.phase)")
    }
    XCTAssertEqual(third.streak, Change.ended(at: 2))
    XCTAssertEqual(session.currentStreak, 0)
    XCTAssertEqual(session.bestStreak, 2)

    // It was saved as it happened, so leaving now loses nothing.
    session.stop()
    XCTAssertEqual(ScoreStore(defaults: defaults).bestStreak(for: .sequence, length: 3), 2)
  }

  func testAMissWithNoStreakSaysNothingAboutStreaks() async {
    let session = makeSession(style: .fixedLength, sequences: [[1, 2]])
    session.start()
    await waitUntil { session.phase == .answering }

    enter([9, 9], into: session)
    guard case .feedback(let feedback) = session.phase else {
      return XCTFail("Expected feedback but the phase is \(session.phase)")
    }
    XCTAssertNil(feedback.streak)
  }

  func testFixedLengthNeverEndsHoweverManyAreMissed() async {
    let session = makeSession(
      style: .fixedLength,
      sequences: Array(repeating: [1, 2], count: 5)
    )
    session.start()

    for _ in 0..<4 {
      await waitUntil { session.phase == .answering }
      enter([9, 9], into: session)
      guard case .feedback(let feedback) = session.phase else {
        return XCTFail("Expected feedback but the phase is \(session.phase)")
      }
      XCTAssertEqual(feedback.verdict, .missed)
      session.continueAfterFeedback()
    }

    await waitUntil { session.phase == .answering }
    XCTAssertEqual(session.roundsPlayed, 4)
    XCTAssertEqual(session.length, 2)
  }

  func testRestartBeginsAgainFromTheStartingLength() async {
    let session = makeSession(sequences: [[1, 2], [3, 4, 5], [6, 7]])
    session.start()
    await waitUntil { session.phase == .answering }
    enter([1, 2], into: session)
    await waitUntil { session.phase == .answering }
    XCTAssertEqual(session.length, 3)

    session.restart()
    await waitUntil { session.phase == .answering }
    XCTAssertEqual(session.target.text, "67")
    XCTAssertEqual(session.length, 2)
    XCTAssertEqual(session.attempt, 1)
  }
}
