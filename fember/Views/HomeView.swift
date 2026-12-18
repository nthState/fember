//
//  HomeView.swift
//  fember
//

import SwiftUI

/// Identifies one launch of the game, so each start presents a fresh `GameView`.
private struct GameLaunch: Identifiable {
  let id = UUID()
  let settings: GameSettings
}

/// The start screen: pick a mode and pace, see your best scores, and begin.
struct HomeView: View {

  @AppStorage("settings.mode") private var mode: GameMode = .sequence
  @AppStorage("settings.startingLength") private var startingLength = 2
  @AppStorage("settings.secondsPerDigit") private var secondsPerDigit = 0.8

  @AppStorage(ScoreStore.key(for: .sequence)) private var bestSequence = 0
  @AppStorage(ScoreStore.key(for: .flash)) private var bestFlash = 0

  @State private var launch: GameLaunch?

  var body: some View {
    NavigationStack {
      Form {
        Section("Mode") {
          Picker("Mode", selection: $mode) {
            ForEach(GameMode.allCases) { option in
              Text(option.title).tag(option)
            }
          }
          .pickerStyle(.segmented)

          Text(mode.summary)
            .font(.footnote)
            .foregroundStyle(.secondary)
        }

        Section {
          VStack(alignment: .leading, spacing: 8) {
            Text(String(format: "%.1f seconds per digit", secondsPerDigit))
            Slider(value: $secondsPerDigit, in: 0.2...2.0, step: 0.1)
          }
          Stepper(startingLabel, value: $startingLength, in: 1...10)
        } header: {
          Text("Difficulty")
        } footer: {
          Text(paceFooter)
        }

        Section("Your best") {
          LabeledContent(GameMode.sequence.title, value: bestText(bestSequence))
          LabeledContent(GameMode.flash.title, value: bestText(bestFlash))
        }
      }
      .navigationTitle("Fember")
      .safeAreaInset(edge: .bottom) {
        startButton
      }
    }
    .fullScreenCover(item: $launch) { launch in
      GameView(settings: launch.settings)
    }
  }

  private var startButton: some View {
    Button {
      launch = GameLaunch(
        settings: GameSettings(
          mode: mode,
          startingLength: startingLength,
          secondsPerDigit: secondsPerDigit
        )
      )
    } label: {
      Text("Start")
        .font(.title3.bold())
        .frame(maxWidth: .infinity)
    }
    .buttonStyle(.borderedProminent)
    .controlSize(.large)
    .padding()
    .background(.bar)
  }

  private var startingLabel: String {
    startingLength == 1 ? "Start with 1 digit" : "Start with \(startingLength) digits"
  }

  private var paceFooter: String {
    switch mode {
    case .sequence: return "Each digit is shown for this long, with a short blank between digits."
    case .flash: return "The number stays up for this long for every digit it has."
    }
  }

  private func bestText(_ span: Int) -> String {
    span == 0 ? "–" : "\(span)"
  }
}

#Preview {
  HomeView()
}
