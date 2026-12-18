//
//  KeypadView.swift
//  fember
//

import SwiftUI

/// An on-screen number pad.
///
/// This is used instead of the system keyboard so the layout never jumps around and
/// the player can see their whole answer at once.
struct KeypadView: View {

  let onDigit: (Int) -> Void
  let onDelete: () -> Void

  private let rows: [[Int]] = [[1, 2, 3], [4, 5, 6], [7, 8, 9]]

  var body: some View {
    VStack(spacing: 12) {
      ForEach(rows, id: \.self) { row in
        HStack(spacing: 12) {
          ForEach(row, id: \.self) { digit in
            key(digit)
          }
        }
      }

      HStack(spacing: 12) {
        Color.clear
          .frame(maxWidth: .infinity, minHeight: KeyButtonStyle.height)

        key(0)

        Button(action: onDelete) {
          Image(systemName: "delete.left")
            .font(.title2)
        }
        .buttonStyle(KeyButtonStyle())
        .accessibilityLabel("Delete")
      }
    }
  }

  private func key(_ digit: Int) -> some View {
    Button {
      onDigit(digit)
    } label: {
      Text("\(digit)")
        .font(Typeface.semibold(28, relativeTo: .title))
    }
    .buttonStyle(KeyButtonStyle())
  }
}

#Preview {
  KeypadView(onDigit: { _ in }, onDelete: {})
    .padding()
    .background(Theme.ground)
    .preferredColorScheme(.dark)
}
