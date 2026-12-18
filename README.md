# Fember

A small memory trainer for numbers. You're shown some digits, they disappear, and then you're asked what they were. Start small, and see how many digits you can hold in your head.

It began as a way to practise remembering a 2FA code between an iPhone and a Mac: look at the code once, remember it, and type it in on the other device.

## How a game works

1. You see a number, and it vanishes.
2. You type it back on the on-screen keypad. The answer is checked as soon as you've typed every digit.
3. What happens next depends on the rounds you picked (see below).

Leading zeros count, so `00000001` is not `1`. Digits can repeat.

### Modes

How the digits are shown:

- **One by one**: digits appear in turn, each replacing the last, with a short blank between them so repeated digits are distinguishable.
- **All at once**: the whole number appears together, then vanishes.

### Rounds

Whether the numbers keep getting longer. Either choice works with either mode.

- **Climb**: get it right and the next round has one more digit. Get it wrong and you can try that length once more. Miss twice at the same length and the game ends. Your score is the longest number you got right, and your best is kept for each mode.
- **Fixed length**: you pick how many digits, and every round has exactly that many. The game never ends and nothing gets longer. A running tally shows how many you've got right, along with your current and best streak of right answers in a row. Close the game when you've had enough. Streaks are kept separately for each length and mode, since five in a row at three digits is a very different feat from five in a row at twelve.

### Settings

- **Mode**: one by one, or all at once.
- **Rounds**: climb, or fixed length.
- **Digits**: for climbing, how many digits the first round has (default 2). For fixed length, how many digits every round has (default 6, up to 20).
- **Time per digit**: how long each digit is shown. In "all at once" mode the number stays up for this long for every digit it has, so both modes give you the same viewing time.

## Building

You need Xcode 16 or later. The app targets iOS 17 and later, because it uses the Observation framework (`@Observable`).

```bash
open fember.xcodeproj
```

Select the `fember` scheme and run. You'll need to choose your own signing team under *Signing & Capabilities*. Run the tests with Cmd-U.

## Code layout

```
fember/
  FemberApp.swift          App entry point
  Game/
    DigitSequence.swift    The digits to remember, and checking an answer
    Progression.swift      The rules: how the game gets harder and when it ends
    GameSession.swift      Runs a game with async/await; one cancellable Task per round
    GameSettings.swift     What the player can configure
    GameMode.swift         One by one, or all at once
    PlayStyle.swift        Climb, or fixed length
    ScoreStore.swift       Best scores, kept in UserDefaults
  Views/                   SwiftUI screens and components
femberTests/               Unit tests for the game logic and the async session
```

The game logic has no UI dependencies. `GameSession` takes its timing and its source of digits as parameters, so the tests run instantly and deterministically without real timers.

## History

The first version of Fember (UIKit app delegate, Combine, a single view) is kept in the git history, up to commit `6ad01fa`.
