import Foundation
import SwiftData
import GasSaverCore

enum VehicleError: Error {
    case invalid([VehicleField: String])
}

/// All UC 3 logic lives here so screens stay thin (NFR 7) and the backend can be
/// swapped later without touching the views.
///
/// Other use cases that need a vehicle should call `activeVehicle()`:
/// UC 7 (compare), UC 9 (calculator), UC 11 (record a fill up).
@MainActor
struct VehicleService {
    let context: ModelContext
    let userId: String

    func vehicles() throws -> [Vehicle] {
        let uid = userId
        let descriptor = FetchDescriptor<Vehicle>(
            predicate: #Predicate { $0.userId == uid },
            sortBy: [SortDescriptor(\.createdAt)]
        )
        return try context.fetch(descriptor)
    }

    func activeVehicle() throws -> Vehicle? {
        try vehicles().first { $0.isActive }
    }

    @discardableResult
    func save(_ input: VehicleInput, editing existing: Vehicle? = nil) throws -> Vehicle {
        // Validate first so a failure changes nothing (UC 3 failed end condition).
        let errors = VehicleValidator.validate(input)
        guard errors.isEmpty,
              let year = input.year, let fuel = input.fuelType,
              let tank = input.tankSize, let mpg = input.mpg
        else { throw VehicleError.invalid(errors) }

        let all = try vehicles()
        let target: Vehicle

        if let existing {
            target = existing
            target.make = input.make
            target.model = input.model
            target.year = year
            target.fuelType = fuel
            target.tankSizeGallons = tank
            target.mpg = mpg
            target.updatedAt = .now
        } else {
            target = Vehicle(userId: userId, make: input.make, model: input.model,
                             year: year, fuelType: fuel, tankSizeGallons: tank,
                             mpg: mpg, isActive: false)
            context.insert(target)
        }

        // Step 4: exactly one active vehicle. The first vehicle becomes active
        // automatically so UC 7 always has one.
        let hasActive = all.contains { $0.isActive }
        if input.makeActive || !hasActive {
            all.forEach { $0.isActive = false }
            target.isActive = true
        }

        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
        return target
    }
}
