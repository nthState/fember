//
//  ResultViews.swift
//  fember
//

import SwiftUI

/// Shown after each answer. A wrong answer reveals the number so the player can see where they slipped.
struct FeedbackView: View {

  let feedback: GameSession.Feedback
  let onContinue: () -> Void

  var body: some View {
    VStack(spacing: 20) {
      Image(systemName: feedback.isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill")
        .font(.system(size: 64))
        .foregroundStyle(feedback.isCorrect ? Color.green : Color.red)

      Text(feedback.isCorrect ? "Well done!" : "Not quite")
        .font(.title.bold())

      if let note = streakNote {
        Text(note.text)
          .font(.headline)
          .foregroundStyle(note.isNewBest ? Color.orange : Color.secondary)
      }

      if !feedback.isCorrect {
        VStack(spacing: 12) {
          labelledRow(
            "It was",
            items: feedback.target.map { DigitRow.Item(character: $0, colour: Color.primary) }
          )
          labelledRow(
            "You typed",
            items: feedback.comparison.map {
              DigitRow.Item(
                character: $0.entered ?? "•",
                colour: $0.isCorrect ? Color.green : Color.red
              )
            }
          )
        }
      }

      if let detail {
        Text(detail)
          .foregroundStyle(.secondary)
      }

      if let buttonTitle {
        Button(buttonTitle, action: onContinue)
          .buttonStyle(.borderedProminent)
          .controlSize(.large)
      }
    }
    .padding(.horizontal)
  }

  private func labelledRow(_ title: String, items: [DigitRow.Item]) -> some View {
    VStack(spacing: 4) {
      Text(title)
        .font(.caption)
        .foregroundStyle(.secondary)
      DigitRow(items: items)
    }
  }

  /// The streak line for fixed-length games, if there is something to say.
  private var streakNote: (text: String, isNewBest: Bool)? {
    guard let streak = feedback.streak else { return nil }
    switch streak {
    case .extended(let length, let isNewBest):
      let text = isNewBest ? "Streak of \(length): a new best!" : "Streak of \(length)"
      return (text, isNewBest)
    case .ended(let length):
      return ("Streak of \(length) ended", false)
    }
  }

  private var detail: String? {
    switch feedback.verdict {
    case .correct, .missed:
      return nil
    case .incorrect(let attemptsLeft):
      return attemptsLeft == 1 ? "One more try at this length." : "\(attemptsLeft) tries left at this length."
    case .finished(let wasCorrect):
      return wasCorrect ? "That is the longest sequence there is." : nil
    }
  }

  private var buttonTitle: String? {
    switch feedback.verdict {
    case .correct: return nil  // moves on by itself
    case .incorrect: return "Try again"
    case .missed: return "Next"
    case .finished: return "See result"
    }
  }
}

/// The end-of-game screen.
struct SummaryView: View {

  let summary: GameSession.Summary
  let onPlayAgain: () -> Void
  let onDone: () -> Void

  var body: some View {
    VStack(spacing: 16) {
      if summary.isNewBest {
        Label("New best!", systemImage: "star.fill")
          .font(.headline)
          .foregroundStyle(Color.orange)
      }

      Text("\(summary.span)")
        .font(.system(size: 96, weight: .bold, design: .rounded))

      Text(summary.span == 1 ? "digit remembered" : "digits remembered")
        .font(.title3)
        .foregroundStyle(.secondary)

      if !summary.isNewBest && summary.previousBest > 0 {
        Text("Your best is \(summary.previousBest)")
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }

      VStack(spacing: 12) {
        Button(action: onPlayAgain) {
          Text("Play again")
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)

        Button(action: onDone) {
          Text("Done")
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
      }
      .controlSize(.large)
      .padding(.top, 24)
    }
    .padding(.horizontal)
  }
}
