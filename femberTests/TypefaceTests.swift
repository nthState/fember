//
//  TypefaceTests.swift
//  femberTests
//

import UIKit
import XCTest
@testable import fember

/// Checks the bundled Space Grotesk faces.
///
/// SwiftUI quietly falls back to the system font when a custom font can't be found, so a
/// typo in a name or a file missing from the app would otherwise go unnoticed. These tests run
/// inside the app, so `Bundle.main` is the real app bundle and its `UIAppFonts` apply.
final class TypefaceTests: XCTestCase {

  func testEveryFaceLoadsByItsPostScriptName() {
    for face in Typeface.Face.allCases {
      XCTAssertNotNil(
        UIFont(name: face.rawValue, size: 17),
        "\(face.rawValue) could not be loaded. Is it in the app target and listed under UIAppFonts?"
      )
    }
  }

  func testEveryFaceIsInTheBundleAndListedInInfoPlist() {
    let listed = Bundle.main.object(forInfoDictionaryKey: "UIAppFonts") as? [String] ?? []

    for face in Typeface.Face.allCases {
      XCTAssertTrue(
        listed.contains(face.fileName),
        "\(face.fileName) is missing from UIAppFonts in Info.plist"
      )
      XCTAssertNotNil(
        Bundle.main.url(forResource: face.rawValue, withExtension: "ttf"),
        "\(face.fileName) is not in the app bundle. Is it in Copy Bundle Resources?"
      )
    }
  }

  func testEveryListedFontIsAFaceTheCodeKnowsAbout() {
    // Catches a font that is bundled but never used, which only adds to the app's size.
    let listed = Bundle.main.object(forInfoDictionaryKey: "UIAppFonts") as? [String] ?? []
    let known = Set(Typeface.Face.allCases.map(\.fileName))
    XCTAssertEqual(Set(listed), known)
  }

  // MARK: Digit cells

  /// Each character sits in a cell `DigitFont.cellWidth` wide. A digit wider than its cell
  /// would be squeezed against its neighbours, so every digit has to fit with room to spare.
  func testEveryDigitFitsInsideItsCell() throws {
    let reference: CGFloat = 100

    for face in Typeface.Face.allCases {
      let font = try XCTUnwrap(UIFont(name: face.rawValue, size: reference))
      for character in "0123456789•" {
        let width = (String(character) as NSString).size(withAttributes: [.font: font]).width
        XCTAssertLessThan(
          width / reference,
          DigitFont.cellWidth,
          "\(character) in \(face.rawValue) is wider than its cell"
        )
      }
    }
  }

  func testTwentyDigitsStillFitAcrossAPhone() {
    let size = DigitFont.size(forDigitCount: 20, maximum: 120)
    let rowWidth = size * DigitFont.cellWidth * 20
    XCTAssertLessThanOrEqual(rowWidth, 340.001)
  }

  func testASingleDigitUsesTheLargestSize() {
    XCTAssertEqual(DigitFont.size(forDigitCount: 1, maximum: 120), 120)
  }
}
