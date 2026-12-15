import Foundation
import Supabase

/// A vehicle row as read from the `vehicles` table.
struct VehicleRow: Codable {
    var id: UUID
    var make: String
    var model: String
    var year: Int
    var fuelType: String
    var tankSizeGallons: Double
    var mpg: Double
    var isActive: Bool

    enum CodingKeys: String, CodingKey {
        case id, make, model, year, mpg
        case fuelType = "fuel_type"
        case tankSizeGallons = "tank_size_gallons"
        case isActive = "is_active"
    }
}

/// A vehicle as written to the table. It leaves out `is_active` on purpose:
/// the active vehicle is switched only by `set_active_vehicle`, so editing a
/// vehicle never changes which one is active. `user_id` is filled in by the
/// database from the signed-in user.
struct VehicleWrite: Encodable {
    var id: UUID
    var make: String
    var model: String
    var year: Int
    var fuelType: String
    var tankSizeGallons: Double
    var mpg: Double

    enum CodingKeys: String, CodingKey {
        case id, make, model, year, mpg
        case fuelType = "fuel_type"
        case tankSizeGallons = "tank_size_gallons"
    }
}

/// All Supabase calls for vehicles. Uses the shared client from SupabaseService.
enum VehicleRemote {
    static func fetchAll() async throws -> [VehicleRow] {
        try await SupabaseService.client
            .from("vehicles")
            .select()
            .order("created_at", ascending: true)
            .execute()
            .value
    }

    /// Insert or update by id, so retrying a save never creates a duplicate.
    static func upsert(_ row: VehicleWrite) async throws {
        try await SupabaseService.client
            .from("vehicles")
            .upsert(row)
            .execute()
    }

    static func setActive(_ id: UUID) async throws {
        try await SupabaseService.client
            .rpc("set_active_vehicle", params: ["p_vehicle_id": id.uuidString])
            .execute()
    }
}
