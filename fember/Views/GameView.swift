//
//  GameView.swift
//  fember
//

import SwiftUI

/// The game screen. It owns a `GameSession` and renders whatever phase the session is in.
@MainActor
struct GameView: View {

  @State private var session: GameSession
  @Environment(\.dismiss) private var dismiss

  init(settings: GameSettings) {
    _session = State(initialValue: GameSession(settings: settings))
  }

  var body: some View {
    VStack(spacing: 24) {
      header

      stage
        .frame(maxWidth: .infinity, maxHeight: .infinity)

      KeypadView(
        onDigit: { session.enter(digit: $0) },
        onDelete: { session.deleteLast() }
      )
      .opacity(isAnswering ? 1 : 0.3)
      .disabled(!isAnswering)
    }
    .frame(maxWidth: 560)  // keeps the keypad a sensible size on iPad
    .padding()
    .frame(maxWidth: .infinity)
    .foregroundStyle(Theme.text)
    .background(Theme.ground.ignoresSafeArea())
    .onAppear { session.start() }
    .onDisappear { session.stop() }
  }

  // MARK: Pieces

  private var header: some View {
    HStack {
      Button {
        dismiss()
      } label: {
        Image(systemName: "xmark.circle.fill")
          .font(.title)
          .foregroundStyle(.secondary)
      }
      .accessibilityLabel("Close")

      Spacer()

      VStack(spacing: 2) {
        Text(digitsLabel(session.length))
          .font(.headline)
        ForEach(statusLines.indices, id: \.self) { index in
          Text(statusLines[index])
            .font(.caption)
            .foregroundStyle(.secondary)
        }
      }
      .opacity(showsStatus ? 1 : 0)

      Spacer()

      // Mirrors the close button so the status stays centred.
      Image(systemName: "xmark.circle.fill")
        .font(.title)
        .hidden()
    }
  }

  @ViewBuilder
  private var stage: some View {
    switch session.phase {
    case .idle, .gettingReady:
      Text("Get ready")
        .font(.title2)
        .foregroundStyle(.secondary)

    case .presenting:
      DigitDisplay(text: session.shown)

    case .answering:
      VStack(spacing: 16) {
        Text("What were the numbers?")
          .font(.title3)
          .foregroundStyle(.secondary)
        AnswerView(answer: session.answer, length: session.target.count)
      }

    case .feedback(let feedback):
      FeedbackView(feedback: feedback, onContinue: { session.continueAfterFeedback() })

    case .finished(let summary):
      SummaryView(
        summary: summary,
        onPlayAgain: { session.restart() },
        onDone: { dismiss() }
      )
    }
  }

  // MARK: State helpers

  private var isAnswering: Bool {
    session.phase == .answering
  }

  /// The length and attempt only make sense while a round is under way.
  private var showsStatus: Bool {
    switch session.phase {
    case .gettingReady, .presenting, .answering: return true
    case .idle, .feedback, .finished: return false
    }
  }

  /// Climbing games count attempts at a length. Fixed-length games show the streak and a running tally.
  private var statusLines: [String] {
    switch session.settings.style {
    case .climbing:
      return ["Attempt \(session.attempt) of \(session.attemptsPerLength)"]
    case .fixedLength:
      let best = session.bestStreak == 0 ? "–" : "\(session.bestStreak)"
      return [
        "Streak \(session.currentStreak) · Best \(best)",
        "\(session.correctCount) of \(session.roundsPlayed) correct",
      ]
    }
  }

  private func digitsLabel(_ count: Int) -> String {
    count == 1 ? "1 digit" : "\(count) digits"
  }
}

#Preview {
  GameView(settings: GameSettings())
    .preferredColorScheme(.dark)
    .tint(Theme.accent)
}
