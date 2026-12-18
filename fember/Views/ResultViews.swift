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
        .foregroundStyle(feedback.isCorrect ? Theme.success : Theme.accent)

      Text(feedback.isCorrect ? "Well done!" : "Not quite")
        .font(Typeface.bold(28, relativeTo: .title))

      if let note = streakNote {
        if note.isNewBest {
          Text(note.text)
            .font(Typeface.bold(13, relativeTo: .footnote))
            .foregroundStyle(Theme.night)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Theme.accent, in: Capsule())
        } else {
          Text(note.text)
            .font(.headline)
            .foregroundStyle(.secondary)
        }
      }

      if !feedback.isCorrect {
        VStack(spacing: 12) {
          labelledRow(
            "It was",
            items: feedback.target.map { DigitRow.Item(character: $0, colour: Theme.text) }
          )
          labelledRow(
            "You typed",
            items: feedback.comparison.map {
              DigitRow.Item(
                character: $0.entered ?? "•",
                colour: $0.isCorrect ? Theme.success : Theme.accent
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
          .buttonStyle(PrimaryButtonStyle())
          .padding(.top, 4)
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
      ElephantMark()
        .frame(width: 96, height: 96)

      if summary.isNewBest {
        Label("New best!", systemImage: "star.fill")
          .font(.headline)
          .foregroundStyle(Theme.accent)
      }

      Text("\(summary.span)")
        .font(Typeface.bold(96))

      Text(summary.span == 1 ? "digit remembered" : "digits remembered")
        .font(.title3)
        .foregroundStyle(.secondary)

      if !summary.isNewBest && summary.previousBest > 0 {
        Text("Your best is \(summary.previousBest)")
          .font(.subheadline)
          .foregroundStyle(.secondary)
      }

      VStack(spacing: 12) {
        Button("Play again", action: onPlayAgain)
          .buttonStyle(PrimaryButtonStyle())

        Button("Done", action: onDone)
          .buttonStyle(SecondaryButtonStyle())
      }
      .padding(.top, 24)
    }
    .padding(.horizontal)
  }
}
