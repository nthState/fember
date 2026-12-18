# Fember

A small memory trainer for numbers. You're shown some digits, they disappear, and then you're asked what they were. Start small, and see how many digits you can hold in your head.

It began as a way to practise remembering a 2FA code between an iPhone and a Mac: look at the code once, remember it, and type it in on the other device.

## How a game works

1. You see a number, and it vanishes.
2. You type it back on the on-screen keypad. The answer is checked as soon as you've typed every digit.
3. Get it right and the next round has one more digit. Get it wrong and you can try that length once more. Miss twice at the same length and the game ends.
4. Your score is the longest number you got right. Your best score is kept for each mode.

Leading zeros count, so `00000001` is not `1`. Digits can repeat.

### Modes

- **One by one**: digits appear in turn, each replacing the last, with a short blank between them so repeated digits are distinguishable.
- **All at once**: the whole number appears together, then vanishes.

### Settings

- **Mode**: one by one, or all at once.
- **Time per digit**: how long each digit is shown. In "all at once" mode the number stays up for this long for every digit it has, so both modes give you the same viewing time.
- **Starting length**: how many digits the first round has (default 2).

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
    ScoreStore.swift       Best scores, kept in UserDefaults
  Views/                   SwiftUI screens and components
femberTests/               Unit tests for the game logic and the async session
```

The game logic has no UI dependencies. `GameSession` takes its timing and its source of digits as parameters, so the tests run instantly and deterministically without real timers.

## History

The first version of Fember (UIKit app delegate, Combine, a single view) is kept in the git history, up to commit `6ad01fa`.
