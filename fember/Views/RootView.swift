//
//  RootView.swift
//  fember
//

import SwiftUI

/// Shows the onboarding screens the first time the app opens, and the start screen after that.
struct RootView: View {

  @AppStorage("onboarding.completed") private var completed = false

  var body: some View {
    Group {
      if completed {
        HomeView()
      } else {
        OnboardingView { completed = true }
      }
    }
    .animation(.easeInOut(duration: 0.3), value: completed)
  }
}

#Preview {
  RootView()
    .preferredColorScheme(.dark)
    .tint(Theme.accent)
}
