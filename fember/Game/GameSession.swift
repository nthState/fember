//
//  GameSession.swift
//  fember
//

import Foundation
import Observation

/// Runs one game: shows the digits, collects the answer, and moves from round to round.
///
/// Presentation is driven by async/await. Each round is a single `Task` that sleeps
/// between digits. Cancelling it (when the player leaves, or a new round begins) stops it
/// at the next suspension point, so a stale timer can never hide a newer number early.
@MainActor
@Observable
final class GameSession {

  // MARK: Types

  /// Where the game currently is.
  enum Phase: Equatable {
    /// Created, but `start()` hasn't been called.
    case idle
    /// A short pause before the digits appear.
    case gettingReady
    /// The digits are being shown (see `shown`).
    case presenting
    /// Waiting for the player to type what they remember.
    case answering
    /// The result of the last answer.
    case feedback(Feedback)
    /// The game is over.
    case finished(Summary)
  }

  /// What happened to the player's last answer.
  struct Feedback: Equatable {
    enum Verdict: Equatable {
      /// Correct. The game moves on by itself.
      case correct
      /// Wrong, but the player may try this length again.
      case incorrect(attemptsLeft: Int)
      /// Wrong in fixed-length play. There is no limit, so the next round is a new number of the same length.
      case missed
      /// The last answer of the game, right or wrong.
      case finished(wasCorrect: Bool)
    }

    /// What happened to the player's streak of right answers. Only fixed-length play keeps streaks.
    enum StreakChange: Equatable {
      /// The streak grew to this length. `isNewBest` is true when it beat the saved best (and is at least 2).
      case extended(to: Int, isNewBest: Bool)
      /// A wrong answer ended a streak of this length.
      case ended(at: Int)
    }

    let verdict: Verdict
    let target: String
    let answer: String
    let comparison: [DigitSequence.Comparison]

    /// `nil` in climbing games, and when a wrong answer ended no streak.
    let streak: StreakChange?

    var isCorrect: Bool {
      switch verdict {
      case .correct: return true
      case .incorrect, .missed: return false
      case .finished(let wasCorrect): return wasCorrect
      }
    }
  }

  /// The final result of a game.
  struct Summary: Equatable {
    let mode: GameMode
    /// The longest sequence answered correctly (0 if none).
    let span: Int
    /// The best span before this game.
    let previousBest: Int

    var isNewBest: Bool { span > 0 && span > previousBest }
  }

  // MARK: State

  let settings: GameSettings

  private(set) var phase: Phase = .idle

  /// What is on screen right now while presenting. `nil` means a blank gap.
  private(set) var shown: String?

  /// What the player has typed so far.
  private(set) var answer = ""

  /// The sequence for the current round.
  private(set) var target = DigitSequence(digits: [])

  private(set) var progression: Progression

  /// Digits in the current round.
  var length: Int { progression.length }

  /// The attempt number at this length, from 1.
  var attempt: Int { progression.attempt }

  var attemptsPerLength: Int { progression.attemptsPerLength }

  /// How many answers have been given so far.
  var roundsPlayed: Int { progression.roundsPlayed }

  /// How many of those were right.
  var correctCount: Int { progression.correctCount }

  /// Right answers in a row, ending at the latest one.
  var currentStreak: Int { progression.currentStreak }

  /// The best saved streak at this length in this mode, kept up to date as streaks beat it.
  /// Only fixed-length play uses it.
  private(set) var bestStreak = 0

  // MARK: Dependencies

  @ObservationIgnored private let scores: ScoreStore
  @ObservationIgnored private let makeSequence: @MainActor (Int) -> DigitSequence
  @ObservationIgnored private let pause: @MainActor (Duration) async throws -> Void
  @ObservationIgnored private var task: Task<Void, Never>?

  /// The result of a finished game, held back until the player has seen the last answer's feedback.
  @ObservationIgnored private var pendingSummary: Summary?

  /// How long the "get ready" beat lasts before each round.
  private static let readyDelay = Duration.milliseconds(900)

  /// How long a correct answer stays on screen before the next round.
  private static let successDelay = Duration.milliseconds(1100)

  /// - Parameters:
  ///   - makeSequence: Produces the digits for a round of the given length. Tests replace this.
  ///   - pause: Sleeps for a duration, throwing if cancelled. Tests replace this with an instant version.
  init(
    settings: GameSettings,
    scores: ScoreStore = ScoreStore(),
    makeSequence: @escaping @MainActor (Int) -> DigitSequence = { DigitSequence.random(length: $0) },
    pause: @escaping @MainActor (Duration) async throws -> Void = { try await Task.sleep(for: $0) }
  ) {
    self.settings = settings
    self.scores = scores
    self.makeSequence = makeSequence
    self.pause = pause
    let progression = settings.makeProgression()
    self.progression = progression
    self.bestStreak = scores.bestStreak(for: settings.mode, length: progression.length)
  }

  // MARK: Controls

  /// Starts the game, unless it has already started.
  func start() {
    guard phase == .idle else { return }
    startRound()
  }

  /// Abandons the current game and starts a fresh one.
  func restart() {
    task?.cancel()
    pendingSummary = nil
    progression = settings.makeProgression()
    startRound()
  }

  /// Stops anything in flight. Call when the player leaves the game.
  func stop() {
    task?.cancel()
    task = nil
  }

  /// Adds a digit to the answer, and submits it once it is complete.
  func enter(digit: Int) {
    guard phase == .answering, (0...9).contains(digit), answer.count < target.count else { return }
    answer.append(String(digit))
    if answer.count == target.count {
      submit()
    }
  }

  func deleteLast() {
    guard phase == .answering, !answer.isEmpty else { return }
    answer.removeLast()
  }

  /// Moves on after a wrong answer. A correct answer moves on by itself, so this ignores it.
  func continueAfterFeedback() {
    guard case .feedback(let feedback) = phase else { return }
    if case .correct = feedback.verdict { return }
    advance()
  }

  // MARK: Rounds

  private func startRound() {
    task?.cancel()

    // Switch straight away, so the screen never shows the previous round while the task spins up.
    answer = ""
    shown = nil
    phase = .gettingReady

    task = Task { [weak self] in
      await self?.playRound()
    }
  }

  /// Plays the "get ready" beat and the presentation, then waits for an answer.
  ///
  /// This is internal rather than private so tests can await a whole round directly.
  func playRound() async {
    do {
      answer = ""
      shown = nil
      target = makeSequence(progression.length)
      phase = .gettingReady
      try await wait(Self.readyDelay)

      phase = .presenting
      try await present(target)

      phase = .answering
    } catch {
      // Cancelled: the player left, or a newer round replaced this one.
    }
  }

  private func present(_ sequence: DigitSequence) async throws {
    switch settings.mode {
    case .sequence:
      for digit in sequence.digits {
        shown = String(digit)
        try await wait(settings.digitDuration)
        shown = nil
        try await wait(settings.gapDuration)
      }
    case .flash:
      shown = sequence.text
      try await wait(settings.flashDuration(forLength: sequence.count))
      shown = nil
    }
  }

  /// Sleeps, then checks for cancellation even if the injected `pause` ignores it.
  private func wait(_ duration: Duration) async throws {
    try await pause(duration)
    try Task.checkCancellation()
  }

  // MARK: Answers

  private func submit() {
    let isCorrect = target.matches(answer)
    let comparison = target.compare(with: answer)
    let streakBefore = progression.currentStreak
    let outcome = progression.record(correct: isCorrect)
    let streakChange = trackStreak(isCorrect: isCorrect, previousStreak: streakBefore)

    // Save the score as soon as the game ends, not when the player taps "See result",
    // so closing the game from the last feedback screen doesn't lose it.
    if progression.isFinished {
      let mode = settings.mode
      let span = progression.longestCorrect
      let previousBest = scores.best(for: mode)
      scores.record(span: span, for: mode)
      pendingSummary = Summary(mode: mode, span: span, previousBest: previousBest)
    }

    let verdict: Feedback.Verdict
    switch outcome {
    case .advanced:
      verdict = .correct
    case .retry(let attemptsLeft):
      verdict = .incorrect(attemptsLeft: attemptsLeft)
    case .repeated:
      verdict = isCorrect ? .correct : .missed
    case .finished:
      verdict = .finished(wasCorrect: isCorrect)
    }

    phase = .feedback(
      Feedback(
        verdict: verdict,
        target: target.text,
        answer: answer,
        comparison: comparison,
        streak: streakChange
      )
    )

    if case .correct = verdict {
      scheduleAutoAdvance()
    }
  }

  /// Updates and saves the best streak. Only fixed-length play keeps streaks.
  ///
  /// The best is saved as soon as a streak beats it, not when the game ends, because a
  /// fixed-length game only ends when the player walks away.
  private func trackStreak(isCorrect: Bool, previousStreak: Int) -> Feedback.StreakChange? {
    guard settings.style == .fixedLength else { return nil }

    guard isCorrect else {
      return previousStreak > 0 ? .ended(at: previousStreak) : nil
    }

    let streak = progression.currentStreak
    let beatBest = scores.recordStreak(streak, for: settings.mode, length: target.count)
    bestStreak = max(bestStreak, streak)

    // A first right answer beating "no streak yet" isn't worth a fanfare.
    return .extended(to: streak, isNewBest: beatBest && streak >= 2)
  }

  private func scheduleAutoAdvance() {
    task?.cancel()
    task = Task { [weak self] in
      guard let self else { return }
      do {
        try await self.wait(Self.successDelay)
        self.advance()
      } catch {
        // Cancelled: the player left.
      }
    }
  }

  /// Starts the next round, or shows the result if the game has ended.
  private func advance() {
    if let summary = pendingSummary {
      pendingSummary = nil
      phase = .finished(summary)
    } else {
      startRound()
    }
  }
}
