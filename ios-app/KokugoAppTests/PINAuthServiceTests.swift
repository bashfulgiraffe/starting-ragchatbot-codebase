import XCTest
@testable import KokugoApp

final class PINAuthServiceTests: XCTestCase {
    func testVerifySucceedsForCorrectPIN() {
        let service = PINAuthService()
        let credentials = service.hash(pin: "1234")
        XCTAssertTrue(service.verify(pin: "1234", hash: credentials.hash, salt: credentials.salt))
    }

    func testVerifyFailsForWrongPIN() {
        let service = PINAuthService()
        let credentials = service.hash(pin: "1234")
        XCTAssertFalse(service.verify(pin: "0000", hash: credentials.hash, salt: credentials.salt))
    }

    func testSamePINProducesDifferentHashesWithDifferentSalts() {
        let service = PINAuthService()
        let first = service.hash(pin: "1234")
        let second = service.hash(pin: "1234")
        XCTAssertNotEqual(first.salt, second.salt)
        XCTAssertNotEqual(first.hash, second.hash)
    }
}
