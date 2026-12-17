import Foundation
import SwiftData
import GasSaverCore

/// Vehicle entity from the SRS conceptual data table.
/// Belongs to a User; used by Fill Up and Calculation.
@Model
final class Vehicle {
    @Attribute(.unique) var vehicleId: UUID
    var userId: String
    var make: String
    var model: String
    var year: Int
    var fuelType: FuelType
    var tankSizeGallons: Double
    var mpg: Double
    var photoData: Data?
    var vehicleClass: String?
    var epaVehicleId: String?
    var isActive: Bool
    var createdAt: Date
    var updatedAt: Date

    init(userId: String, make: String, model: String, year: Int,
         fuelType: FuelType, tankSizeGallons: Double, mpg: Double, isActive: Bool,
         photoData: Data? = nil, vehicleClass: String? = nil, epaVehicleId: String? = nil) {
        self.vehicleId = UUID()
        self.userId = userId
        self.make = make
        self.model = model
        self.year = year
        self.fuelType = fuelType
        self.tankSizeGallons = tankSizeGallons
        self.mpg = mpg
        self.photoData = photoData
        self.vehicleClass = vehicleClass
        self.epaVehicleId = epaVehicleId
        self.isActive = isActive
        self.createdAt = .now
        self.updatedAt = .now
    }

    var displayName: String { "\(year) \(make) \(model)" }
    var fullTankRangeMiles: Double { FuelMath.fullTankRange(mpg: mpg, tankGallons: tankSizeGallons) }
}
