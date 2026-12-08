import XCTest
@testable import GasSaverCore

final class VehicleValidatorTests: XCTestCase {
    private func valid() -> VehicleInput {
        VehicleInput(make: "Honda", model: "Civic", year: 2020,
                     fuelType: .regular, tankSize: 12.4, mpg: 33)
    }

    func testValidInputHasNoErrors() {
        XCTAssertTrue(VehicleValidator.validate(valid(), currentYear: 2026).isEmpty)
    }

    func testMissingMakeIsRejected() {          // UC 3 extension 2a
        var i = valid(); i.make = "   "
        XCTAssertNotNil(VehicleValidator.validate(i, currentYear: 2026)[.make])
    }

    func testMissingFuelTypeIsRejected() {      // UC 3 extension 2b
        var i = valid(); i.fuelType = nil
        XCTAssertNotNil(VehicleValidator.validate(i, currentYear: 2026)[.fuelType])
    }

    func testOutOfRangeMPGIsRejected() {
        var i = valid(); i.mpg = 500
        XCTAssertNotNil(VehicleValidator.validate(i, currentYear: 2026)[.mpg])
    }

    func testZeroTankIsRejected() {
        var i = valid(); i.tankSize = 0
        XCTAssertNotNil(VehicleValidator.validate(i, currentYear: 2026)[.tankSize])
    }

    func testFarFutureYearIsRejected() {
        var i = valid(); i.year = 2099
        XCTAssertNotNil(VehicleValidator.validate(i, currentYear: 2026)[.year])
    }

    func testMultipleErrorsAreAllReported() {
        let errors = VehicleValidator.validate(VehicleInput(), currentYear: 2026)
        XCTAssertEqual(errors.count, 6)
    }
}
