//
//  FemberApp.swift
//  fember
//

import SwiftUI

@main
struct FemberApp: App {
  var body: some Scene {
    WindowGroup {
      HomeView()
        .preferredColorScheme(.dark)
        .tint(Theme.accent)
    }
  }
}
