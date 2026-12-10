import XCTest
@testable import GasSaverCore

final class FuelMathTests: XCTestCase {
    func testFullTankRange() {
        XCTAssertEqual(FuelMath.fullTankRange(mpg: 30, tankGallons: 10), 300, accuracy: 0.001)
    }

    func testFillUpCost() {
        XCTAssertEqual(FuelMath.fillUpCost(gallons: 10, pricePerGallon: 4.50), 45, accuracy: 0.001)
    }

    func testCostPerMile() {
        XCTAssertEqual(FuelMath.costPerMile(mpg: 30, pricePerGallon: 3.0)!, 0.1, accuracy: 0.001)
    }

    func testTripCost() {
        XCTAssertEqual(FuelMath.tripCost(miles: 150, mpg: 30, pricePerGallon: 4.0)!, 20, accuracy: 0.001)
    }

    func testZeroMPGReturnsNil() {
        XCTAssertNil(FuelMath.gallonsNeeded(miles: 100, mpg: 0))
        XCTAssertNil(FuelMath.costPerMile(mpg: 0, pricePerGallon: 3))
    }
}
