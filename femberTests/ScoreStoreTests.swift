//
//  ScoreStoreTests.swift
//  femberTests
//

import XCTest
@testable import fember

final class ScoreStoreTests: XCTestCase {

  /// A store backed by an empty `UserDefaults` that is removed again when the test ends.
  private func makeStore() -> ScoreStore {
    let name = "fember.tests.\(UUID().uuidString)"
    addTeardownBlock {
      UserDefaults(suiteName: name)?.removePersistentDomain(forName: name)
    }
    return ScoreStore(defaults: UserDefaults(suiteName: name)!)
  }

  func testStartsAtZero() {
    let store = makeStore()
    XCTAssertEqual(store.best(for: .sequence), 0)
    XCTAssertEqual(store.best(for: .flash), 0)
  }

  func testOnlyKeepsImprovements() {
    let store = makeStore()
    XCTAssertTrue(store.record(span: 5, for: .sequence))
    XCTAssertFalse(store.record(span: 5, for: .sequence))
    XCTAssertFalse(store.record(span: 3, for: .sequence))
    XCTAssertEqual(store.best(for: .sequence), 5)
    XCTAssertTrue(store.record(span: 6, for: .sequence))
    XCTAssertEqual(store.best(for: .sequence), 6)
  }

  func testModesKeepSeparateScores() {
    let store = makeStore()
    store.record(span: 7, for: .flash)
    XCTAssertEqual(store.best(for: .flash), 7)
    XCTAssertEqual(store.best(for: .sequence), 0)
  }
}
