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

/// The elephant, the name, and the tagline, at the top of the start screen.
private struct BrandHeader: View {

  var body: some View {
    VStack(spacing: 6) {
      ElephantMark()
        .frame(width: 150, height: 150)
        .overlay(alignment: .topTrailing) {
          Text("748")
            .font(.system(.footnote, design: .rounded, weight: .bold))
            .monospacedDigit()
            .tracking(1)
            .foregroundStyle(Theme.night)
            .padding(.horizontal, 12)
            .padding(.vertical, 5)
            .background(Theme.accent, in: Capsule())
        }

      Text("fember")
        .font(.system(size: 46, weight: .semibold))
        .tracking(-1)
        .foregroundStyle(Theme.text)
        .accessibilityAddTraits(.isHeader)

      Text("Hold on to it.")
        .font(.subheadline)
        .foregroundStyle(.secondary)
    }
    .frame(maxWidth: .infinity)
    .padding(.top, 8)
  }
}

/// The start screen: pick a mode and pace, see your best scores, and begin.
struct HomeView: View {

  @AppStorage("settings.mode") private var mode: GameMode = .sequence
  @AppStorage("settings.style") private var style: PlayStyle = .climbing
  @AppStorage("settings.startingLength") private var startingLength = 2
  @AppStorage("settings.fixedLength") private var fixedLength = 6
  @AppStorage("settings.secondsPerDigit") private var secondsPerDigit = 0.8

  @AppStorage(ScoreStore.key(for: .sequence)) private var bestSequence = 0
  @AppStorage(ScoreStore.key(for: .flash)) private var bestFlash = 0

  @State private var launch: GameLaunch?

  var body: some View {
    Form {
      Section {
        BrandHeader()
          .listRowBackground(Color.clear)
          .listRowInsets(EdgeInsets())
      }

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
      .listRowBackground(Theme.surface)

      Section("Rounds") {
        Picker("Rounds", selection: $style) {
          ForEach(PlayStyle.allCases) { option in
            Text(option.title).tag(option)
          }
        }
        .pickerStyle(.segmented)

        Text(style.summary)
          .font(.footnote)
          .foregroundStyle(.secondary)

        if style == .fixedLength {
          Stepper(fixedLabel, value: $fixedLength, in: 1...Progression.maximumLength)
        } else {
          Stepper(startingLabel, value: $startingLength, in: 1...10)
        }
      }
      .listRowBackground(Theme.surface)

      Section {
        VStack(alignment: .leading, spacing: 8) {
          Text(String(format: "%.1f seconds per digit", secondsPerDigit))
          Slider(value: $secondsPerDigit, in: 0.2...2.0, step: 0.1)
        }
      } header: {
        Text("Speed")
      } footer: {
        Text(paceFooter)
      }
      .listRowBackground(Theme.surface)

      Section {
        LabeledContent(GameMode.sequence.title, value: bestText(bestSequence))
        LabeledContent(GameMode.flash.title, value: bestText(bestFlash))
        if style == .fixedLength {
          LabeledContent(streakLabel, value: bestText(bestStreak))
        }
      } header: {
        Text("Your best")
      } footer: {
        Text(
          "Climbing games record the longest number you got right. Fixed-length games record your longest streak of right answers at that length."
        )
      }
      .listRowBackground(Theme.surface)
    }
    .scrollContentBackground(.hidden)
    .background(Theme.ground)
    .safeAreaInset(edge: .bottom) {
      startButton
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
          style: style,
          startingLength: style == .fixedLength ? fixedLength : startingLength,
          secondsPerDigit: secondsPerDigit
        )
      )
    } label: {
      Text("Start")
    }
    .buttonStyle(PrimaryButtonStyle())
    .padding(.horizontal)
    .padding(.top, 12)
    .padding(.bottom, 8)
    .background(Theme.ground)
  }

  private var startingLabel: String {
    startingLength == 1 ? "Start with 1 digit" : "Start with \(startingLength) digits"
  }

  private var fixedLabel: String {
    fixedLength == 1 ? "1 digit every round" : "\(fixedLength) digits every round"
  }

  /// The saved best streak for the length and mode currently selected.
  /// Read fresh each time the view updates, which includes returning from a game.
  private var bestStreak: Int {
    ScoreStore().bestStreak(for: mode, length: fixedLength)
  }

  private var streakLabel: String {
    let digits = fixedLength == 1 ? "1 digit" : "\(fixedLength) digits"
    return "Streak at \(digits), \(mode.title.lowercased())"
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
    .preferredColorScheme(.dark)
    .tint(Theme.accent)
}
