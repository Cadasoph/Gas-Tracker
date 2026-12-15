import Foundation
import SwiftData
import GasSaverCore

enum VehicleError: Error {
    case invalid([VehicleField: String])
}

/// All UC 3 logic lives here so screens stay thin (NFR 7).
/// Supabase is the source of truth. SwiftData holds a local copy for the screens.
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

    /// Loads the driver's vehicles from Supabase into the local copy.
    /// Call it when the Vehicle tab appears.
    func refresh() async throws {
        let rows = try await VehicleRemote.fetchAll()   // throws before anything local changes
        let local = try vehicles()
        var seen = Set<UUID>()

        for row in rows {
            seen.insert(row.id)
            let fuel = FuelType(rawValue: row.fuelType) ?? .regular
            if let v = local.first(where: { $0.vehicleId == row.id }) {
                v.make = row.make
                v.model = row.model
                v.year = row.year
                v.fuelType = fuel
                v.tankSizeGallons = row.tankSizeGallons
                v.mpg = row.mpg
                v.isActive = row.isActive
            } else {
                let v = Vehicle(userId: userId, make: row.make, model: row.model,
                                year: row.year, fuelType: fuel,
                                tankSizeGallons: row.tankSizeGallons, mpg: row.mpg,
                                isActive: row.isActive)
                v.vehicleId = row.id
                context.insert(v)
            }
        }

        // Anything stored locally that Supabase doesn't have is stale.
        for v in local where !seen.contains(v.vehicleId) {
            context.delete(v)
        }
        try context.save()
    }

    @discardableResult
    func save(_ input: VehicleInput, editing existing: Vehicle? = nil) async throws -> Vehicle {
        // Validate first so a failure changes nothing (UC 3 failed end condition).
        let errors = VehicleValidator.validate(input)
        guard errors.isEmpty,
              let year = input.year, let fuel = input.fuelType,
              let tank = input.tankSize, let mpg = input.mpg
        else { throw VehicleError.invalid(errors) }

        let all = try vehicles()
        let id = existing?.vehicleId ?? UUID()
        // Step 4: exactly one active vehicle. The first vehicle becomes active
        // automatically so UC 7 always has one.
        let makeActive = input.makeActive || !all.contains { $0.isActive }

        // 1. Supabase first. If this throws, the local copy is left unchanged.
        try await VehicleRemote.upsert(VehicleWrite(
            id: id, make: input.make, model: input.model, year: year,
            fuelType: fuel.rawValue, tankSizeGallons: tank, mpg: mpg))
        if makeActive {
            try await VehicleRemote.setActive(id)
        }

        // 2. Then the local copy.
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
            target.vehicleId = id
            context.insert(target)
        }
        if makeActive {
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
