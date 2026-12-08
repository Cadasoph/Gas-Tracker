import SwiftUI
import SwiftData

struct VehicleListView: View {
    @Environment(SessionStore.self) private var session
    @Query(sort: \Vehicle.createdAt) private var allVehicles: [Vehicle]

    @State private var showingAdd = false
    @State private var editing: Vehicle?

    private var vehicles: [Vehicle] {
        allVehicles.filter { $0.userId == session.userId }
    }

    var body: some View {
        NavigationStack {
            Group {
                if vehicles.isEmpty {
                    ContentUnavailableView("No vehicles yet", systemImage: "car",
                        description: Text("Add a vehicle to calculate range and fill-up costs."))
                } else {
                    List(vehicles) { v in
                        Button { editing = v } label: {
                            VehicleRow(vehicle: v)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .navigationTitle("My Vehicles")
            .toolbar {
                Button { showingAdd = true } label: { Label("Add Vehicle", systemImage: "plus") }
            }
            .sheet(isPresented: $showingAdd) {
                VehicleFormView(userId: session.userId, vehicle: nil)
            }
            .sheet(item: $editing) { v in
                VehicleFormView(userId: session.userId, vehicle: v)
            }
        }
    }
}

private struct VehicleRow: View {
    let vehicle: Vehicle

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(vehicle.displayName).font(.headline)
                if vehicle.isActive {
                    Text("Active")
                        .font(.caption.bold())
                        .padding(.horizontal, 8).padding(.vertical, 2)
                        .background(.green.opacity(0.2), in: Capsule())
                }
            }
            Text("\(vehicle.fuelType.label) · \(vehicle.mpg, specifier: "%.1f") MPG · \(vehicle.tankSizeGallons, specifier: "%.1f") gal tank")
                .font(.subheadline).foregroundStyle(.secondary)
            Text("Full-tank range: \(vehicle.fullTankRangeMiles, specifier: "%.0f") miles")
                .font(.footnote).foregroundStyle(.secondary)
        }
    }
}
