//
//  ElephantMark.swift
//  fember
//

import SwiftUI

/// The Fember elephant, seen from the front, drawn in code so it stays sharp at any size.
///
/// It is built from circles and one curled trunk on a 200 × 200 grid, and scales to fit
/// whatever square it is given. The app icon is the same drawing.
struct ElephantMark: View {

  var body: some View {
    Canvas { context, size in
      let scale = min(size.width, size.height) / 200
      let originX = (size.width - 200 * scale) / 2
      let originY = (size.height - 200 * scale) / 2

      func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
        CGPoint(x: originX + x * scale, y: originY + y * scale)
      }

      func disc(_ x: CGFloat, _ y: CGFloat, radius: CGFloat) -> Path {
        Path(
          ellipseIn: CGRect(
            x: originX + (x - radius) * scale,
            y: originY + (y - radius) * scale,
            width: radius * 2 * scale,
            height: radius * 2 * scale
          )
        )
      }

      func line(width: CGFloat) -> StrokeStyle {
        StrokeStyle(lineWidth: width * scale, lineCap: .round, lineJoin: .round)
      }

      // Ears, then the lighter inside of each ear.
      for x: CGFloat in [50, 150] {
        context.fill(disc(x, 100, radius: 46), with: .color(Theme.hazeDark))
        context.fill(disc(x, 100, radius: 29), with: .color(Theme.hazeDeep))
      }

      // Head.
      context.fill(disc(100, 102, radius: 54), with: .color(Theme.haze))

      // Trunk: straight down from the middle of the face, then curling to the right.
      var trunk = Path()
      trunk.move(to: point(100, 122))
      trunk.addLine(to: point(100, 156))
      trunk.addQuadCurve(to: point(124, 178), control: point(100, 178))
      context.stroke(trunk, with: .color(Theme.haze), style: line(width: 32))

      // Tusks.
      var leftTusk = Path()
      leftTusk.move(to: point(75, 136))
      leftTusk.addQuadCurve(to: point(74, 170), control: point(66, 156))
      context.stroke(leftTusk, with: .color(Theme.moon), style: line(width: 9))

      var rightTusk = Path()
      rightTusk.move(to: point(125, 136))
      rightTusk.addQuadCurve(to: point(126, 170), control: point(134, 156))
      context.stroke(rightTusk, with: .color(Theme.moon), style: line(width: 9))

      // Eyes, each with a small highlight.
      for x: CGFloat in [80, 120] {
        context.fill(disc(x, 92, radius: 7), with: .color(Theme.night))
        context.fill(disc(x + 2.5, 89.5, radius: 2.4), with: .color(.white))
      }
    }
    .aspectRatio(1, contentMode: .fit)
    .accessibilityHidden(true)
  }
}

/// The elephant with an amber thought bubble holding a number, as on the start screen.
struct ElephantWithThought: View {

  let number: String

  var body: some View {
    ElephantMark()
      .overlay(alignment: .topTrailing) {
        Text(number)
          .font(Typeface.bold(13, relativeTo: .footnote))
          .tracking(1)
          .foregroundStyle(Theme.night)
          .padding(.horizontal, 12)
          .padding(.vertical, 5)
          .background(Theme.accent, in: Capsule())
      }
  }
}

#Preview {
  ElephantMark()
    .frame(width: 200)
    .padding()
    .background(Theme.ground)
}
