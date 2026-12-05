import Flutter
import UIKit
import XCTest
@testable import Runner

class RunnerTests: XCTestCase {

  func testSpkiWrappingRawUncompressedPoint() {
    var rawPoint = Data([0x04])
    rawPoint.append(Data(repeating: 0xAB, count: 64))
    XCTAssertEqual(rawPoint.count, 65)

    let wrapped = HardwareCryptoHandler.wrapSpkiIfRawPoint(rawPoint)
    XCTAssertEqual(wrapped.count, 91)
    XCTAssertEqual(wrapped.prefix(26), Data([
      0x30, 0x59, 0x30, 0x13, 0x06, 0x07, 0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x02, 0x01,
      0x06, 0x08, 0x2A, 0x86, 0x48, 0xCE, 0x3D, 0x03, 0x01, 0x07, 0x03, 0x42, 0x00,
    ]))

    // Already-SPKI-wrapped bytes must not be double-wrapped.
    let doubleCheck = HardwareCryptoHandler.wrapSpkiIfRawPoint(wrapped)
    XCTAssertEqual(doubleCheck.count, 91)
    XCTAssertEqual(doubleCheck, wrapped)
  }

}
