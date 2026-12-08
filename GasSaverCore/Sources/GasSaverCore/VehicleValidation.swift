import Foundation

public enum VehicleField: Hashable, Sendable {
    case make, model, year, fuelType, tankSize, mpg
}

/// Raw values from the Add/Edit Vehicle form (UC 3 step 1).
public struct VehicleInput: Sendable {
    public var make: String
    public var model: String
    public var year: Int?
    public var fuelType: FuelType?
    public var tankSize: Double?
    public var mpg: Double?
    public var makeActive: Bool

    public init(make: String = "", model: String = "", year: Int? = nil,
                fuelType: FuelType? = nil, tankSize: Double? = nil,
                mpg: Double? = nil, makeActive: Bool = false) {
        self.make = make; self.model = model; self.year = year
        self.fuelType = fuelType; self.tankSize = tankSize
        self.mpg = mpg; self.makeActive = makeActive
    }
}

/// UC 3 step 2 and extensions 2a (missing value) and 2b (unsupported fuel type).
/// Returns one message per invalid field; an empty dictionary means valid.
public enum VehicleValidator {
    public static let mpgRange: ClosedRange<Double> = 1...150
    public static let tankRange: ClosedRange<Double> = 1...60
    public static let earliestYear = 1980

    public static func currentYear() -> Int {
        Calendar.current.component(.year, from: Date())
    }

    public static func yearRange(currentYear: Int = VehicleValidator.currentYear()) -> ClosedRange<Int> {
        earliestYear...(currentYear + 1)
    }

    public static func validate(_ input: VehicleInput,
                                currentYear: Int = VehicleValidator.currentYear()) -> [VehicleField: String] {
        var errors: [VehicleField: String] = [:]

        if input.make.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors[.make] = "Enter the make."
        }
        if input.model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors[.model] = "Enter the model."
        }

        let years = yearRange(currentYear: currentYear)
        if let year = input.year {
            if !years.contains(year) {
                errors[.year] = "Enter a year from \(years.lowerBound) to \(years.upperBound)."
            }
        } else {
            errors[.year] = "Enter the year."
        }

        if input.fuelType == nil {
            errors[.fuelType] = "Choose a supported fuel type."
        }

        if let tank = input.tankSize {
            if !tankRange.contains(tank) {
                errors[.tankSize] = "Tank size should be \(Int(tankRange.lowerBound)) to \(Int(tankRange.upperBound)) gallons."
            }
        } else {
            errors[.tankSize] = "Enter the tank size."
        }

        if let mpg = input.mpg {
            if !mpgRange.contains(mpg) {
                errors[.mpg] = "MPG should be \(Int(mpgRange.lowerBound)) to \(Int(mpgRange.upperBound))."
            }
        } else {
            errors[.mpg] = "Enter the MPG."
        }

        return errors
    }
}
