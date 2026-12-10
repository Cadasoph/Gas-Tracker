import Foundation

/// Pure fuel calculations shared by UC 7 (compare), UC 9 (calculator),
/// UC 11 (record fill up), and UC 12 (pump counter). Rounding rules are an
/// open issue in UC 9, so these return unrounded values; round when displaying.
public enum FuelMath {
    public static func fullTankRange(mpg: Double, tankGallons: Double) -> Double {
        mpg * tankGallons
    }

    public static func range(mpg: Double, gallons: Double) -> Double {
        mpg * gallons
    }

    public static func fillUpCost(gallons: Double, pricePerGallon: Double) -> Double {
        gallons * pricePerGallon
    }

    /// Gallons needed to drive `miles`. Returns nil if mpg is not positive.
    public static func gallonsNeeded(miles: Double, mpg: Double) -> Double? {
        guard mpg > 0 else { return nil }
        return miles / mpg
    }

    /// Fuel cost for one mile. Returns nil if mpg is not positive.
    public static func costPerMile(mpg: Double, pricePerGallon: Double) -> Double? {
        guard mpg > 0 else { return nil }
        return pricePerGallon / mpg
    }

    /// Cost of a trip. Returns nil if mpg is not positive.
    public static func tripCost(miles: Double, mpg: Double, pricePerGallon: Double) -> Double? {
        guard let gallons = gallonsNeeded(miles: miles, mpg: mpg) else { return nil }
        return gallons * pricePerGallon
    }
}
