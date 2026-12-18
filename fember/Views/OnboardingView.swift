//
//  OnboardingView.swift
//  fember
//

import SwiftUI

/// Two short screens that explain the game: watch the number, then type it back.
///
/// Shown once on first launch, and again from "How to play" on the start screen.
struct OnboardingView: View {

  /// The title of the button on the last page.
  let finishTitle: String
  let onFinish: () -> Void

  @State private var page = 0
  private let lastPage = 1

  init(finishTitle: String = "Start playing", onFinish: @escaping () -> Void) {
    self.finishTitle = finishTitle
    self.onFinish = onFinish
  }

  var body: some View {
    VStack(spacing: 0) {
      TabView(selection: $page) {
        watchPage.tag(0)
        typePage.tag(1)
      }
      .tabViewStyle(.page(indexDisplayMode: .always))
      .indexViewStyle(.page(backgroundDisplayMode: .never))

      Button(page == lastPage ? finishTitle : "Next") {
        if page == lastPage {
          onFinish()
        } else {
          withAnimation { page += 1 }
        }
      }
      .buttonStyle(PrimaryButtonStyle())
      .padding(.horizontal)
      .padding(.bottom, 8)
    }
    .frame(maxWidth: 560)  // keeps the column a comfortable width on iPad
    .frame(maxWidth: .infinity)
    .foregroundStyle(Theme.text)
    .background(Theme.ground.ignoresSafeArea())
  }

  // MARK: Pages

  private var watchPage: some View {
    onboardingPage(
      title: "Hold on to it.",
      message: "Fember shows you a number, then hides it. Your job is to remember every digit."
    ) {
      ElephantWithThought(number: "748")
        .frame(width: 200, height: 200)
    }
  }

  private var typePage: some View {
    onboardingPage(
      title: "Then type it back.",
      message: "Get it right and the next number is one digit longer. How long a number can you hold on to?"
    ) {
      VStack(spacing: 16) {
        Image(systemName: "checkmark.circle.fill")
          .font(.system(size: 64))
          .foregroundStyle(Theme.success)

        DigitRow(items: "748".map { DigitRow.Item(character: $0, colour: Theme.success) })
      }
      .frame(height: 200)
    }
  }

  private func onboardingPage<Illustration: View>(
    title: String,
    message: String,
    @ViewBuilder illustration: () -> Illustration
  ) -> some View {
    VStack(spacing: 28) {
      Spacer()

      illustration()
        .accessibilityHidden(true)

      VStack(spacing: 12) {
        Text(title)
          .font(Typeface.bold(32, relativeTo: .largeTitle))
          .accessibilityAddTraits(.isHeader)

        Text(message)
          .font(.title3)
          .foregroundStyle(.secondary)
      }
      .multilineTextAlignment(.center)

      Spacer()
      Spacer()  // leaves room for the page dots
    }
    .padding(.horizontal, 32)
    .padding(.bottom, 24)
  }
}

#Preview {
  OnboardingView(onFinish: {})
    .preferredColorScheme(.dark)
    .tint(Theme.accent)
}
