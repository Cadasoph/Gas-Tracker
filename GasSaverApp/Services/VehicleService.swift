import Foundation
import SwiftData
import Supabase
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

    /// Refresh this user's shared vehicles into the on-device SwiftData cache.
    /// Photos stay local and are preserved when a matching record is refreshed.
    func refreshFromSupabase() async throws {
        let remote: [RemoteVehicle] = try await SupabaseService.client
            .from("vehicles")
            .select()
            .eq("user_id", value: userId)
            .order("created_at", ascending: true)
            .execute()
            .value

        let local = try vehicles()
        for row in remote {
            guard let fuel = FuelType(rawValue: row.fuelType) else { continue }
            let target = local.first(where: { $0.vehicleId == row.vehicleId })
                ?? Vehicle(userId: userId, make: row.make, model: row.model,
                           year: row.year, fuelType: fuel,
                           tankSizeGallons: row.tankSizeGallons, mpg: row.mpg,
                           isActive: row.isActive, vehicleClass: row.vehicleClass,
                           epaVehicleId: row.epaVehicleId)

            target.userId = userId
            target.make = row.make
            target.model = row.model
            target.year = row.year
            target.fuelType = fuel
            target.tankSizeGallons = row.tankSizeGallons
            target.mpg = row.mpg
            target.vehicleClass = row.vehicleClass
            target.epaVehicleId = row.epaVehicleId
            target.isActive = row.isActive
            target.updatedAt = .now
            if !local.contains(where: { $0.vehicleId == row.vehicleId }) {
                target.vehicleId = row.vehicleId
                context.insert(target)
            }
        }
        try context.save()
    }

    @discardableResult
    func save(_ input: VehicleInput, editing existing: Vehicle? = nil,
              photoData: Data? = nil, vehicleClass: String? = nil,
              epaVehicleId: String? = nil) async throws -> Vehicle {
        // Validate first so a failure changes nothing (UC 3 failed end condition).
        let errors = VehicleValidator.validate(input)
        guard errors.isEmpty,
              let year = input.year, let fuel = input.fuelType,
              let tank = input.tankSize, let mpg = input.mpg
        else { throw VehicleError.invalid(errors) }

        let all = try vehicles()
        let target: Vehicle

        // Step 4: exactly one active vehicle. The first vehicle becomes active
        // automatically so UC 7 always has one.
        let hasActive = all.contains { $0.isActive }
        let becomesActive = input.makeActive || !hasActive
        let vehicleId = existing?.vehicleId ?? UUID()
        let isActive = becomesActive || (existing?.isActive ?? false)

        // Supabase is the shared vehicle store. Write before changing SwiftData so
        // a rejected insert (for example, by RLS) is shown to the user as a failure.
        if becomesActive {
            try await SupabaseService.client
                .from("vehicles")
                .update(["is_active": false])
                .eq("user_id", value: userId)
                .execute()
        }
        try await SupabaseService.client
            .from("vehicles")
            .upsert(RemoteVehicle(
                vehicleId: vehicleId,
                userId: userId,
                make: input.make,
                model: input.model,
                year: year,
                fuelType: fuel.rawValue,
                tankSizeGallons: tank,
                mpg: mpg,
                vehicleClass: vehicleClass,
                epaVehicleId: epaVehicleId,
                isActive: isActive
            ), onConflict: "vehicle_id")
            .execute()

        if let existing {
            target = existing
            target.make = input.make
            target.model = input.model
            target.year = year
            target.fuelType = fuel
            target.tankSizeGallons = tank
            target.mpg = mpg
            target.photoData = photoData
            target.vehicleClass = vehicleClass
            target.epaVehicleId = epaVehicleId
            target.updatedAt = .now
        } else {
            target = Vehicle(userId: userId, make: input.make, model: input.model,
                             year: year, fuelType: fuel, tankSizeGallons: tank,
                             mpg: mpg, isActive: isActive, photoData: photoData,
                             vehicleClass: vehicleClass, epaVehicleId: epaVehicleId)
            target.vehicleId = vehicleId
            context.insert(target)
        }
        if becomesActive {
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

private struct RemoteVehicle: Codable {
    let vehicleId: UUID
    let userId: String
    let make: String
    let model: String
    let year: Int
    let fuelType: String
    let tankSizeGallons: Double
    let mpg: Double
    let vehicleClass: String?
    let epaVehicleId: String?
    let isActive: Bool

    enum CodingKeys: String, CodingKey {
        case vehicleId = "vehicle_id"
        case userId = "user_id"
        case make, model, year
        case fuelType = "fuel_type"
        case tankSizeGallons = "tank_size_gallons"
        case mpg
        case vehicleClass = "vehicle_class"
        case epaVehicleId = "epa_vehicle_id"
        case isActive = "is_active"
    }
}
