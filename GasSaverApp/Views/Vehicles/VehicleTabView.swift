import SwiftUI
import SwiftData
import GasSaverCore

/// UC 3 Add or update a vehicle: the Vehicle tab.
/// Shows the active vehicle, lets the driver edit it or add another, and opens
/// VehicleFormView. Uses the prototype's Style, Header, Spec, and Empty views.
struct VehicleTabView: View {
    @Environment(SessionStore.self) private var session
    @Environment(\.modelContext) private var context
    @Query(sort: \Vehicle.createdAt) private var allVehicles: [Vehicle]

    @State private var showingAdd = false
    @State private var editing: Vehicle?
    @State private var signOutError: String?
    @State private var databaseError: String?

    private var vehicles: [Vehicle] {
        allVehicles.filter { $0.userId == session.userId }
    }

    private var active: Vehicle? {
        vehicles.first(where: { $0.isActive }) ?? vehicles.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Header(title: "Your vehicle", subtitle: "Fuel estimates tailored to your car")

                if let vehicle = active {
                    activeCard(vehicle)
                    Button { editing = vehicle } label: { actionLabel("Edit vehicle details", "pencil") }
                    if vehicles.count > 1 { vehicleList }
                    Button { showingAdd = true } label: {
                        Label("Add another vehicle", systemImage: "plus")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(10)
                            .foregroundStyle(Style.green)
                    }
                } else {
                    Empty(icon: "car.side", title: "No vehicle yet",
                          message: "Add your vehicle to see range and fill-up estimates.")
                    Button { showingAdd = true } label: { actionLabel("Add vehicle", "plus") }
                }

                spendCard

                if let signOutError {
                    Text(signOutError).font(.footnote).foregroundStyle(.red)
                }
                if let databaseError {
                    Text(databaseError).font(.footnote).foregroundStyle(.orange)
                }
                Button(role: .destructive) {
                    Task {
                        do { try await session.signOut() }
                        catch { signOutError = error.localizedDescription }
                    }
                } label: {
                    Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(13)
                        .foregroundStyle(.red)
                        .background(Style.card, in: RoundedRectangle(cornerRadius: 14))
                }
                if !session.email.isEmpty {
                    Text("Signed in as \(session.email)")
                        .font(.caption).foregroundStyle(Style.muted).frame(maxWidth: .infinity)
                }
            }
            .padding(20)
            .padding(.bottom, 68)
        }
        .sheet(isPresented: $showingAdd) {
            VehicleFormView(userId: session.userId, vehicle: nil)
        }
        .sheet(item: $editing) { vehicle in
            VehicleFormView(userId: session.userId, vehicle: vehicle)
        }
        .task(id: session.userId) {
            guard !session.userId.isEmpty else { return }
            do {
                try await VehicleService(context: context, userId: session.userId)
                    .refreshFromSupabase()
                databaseError = nil
            } catch {
                databaseError = "Couldn't sync vehicles with Supabase: \(error.localizedDescription)"
            }
        }
    }

    private func activeCard(_ v: Vehicle) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            VehicleArtwork(photoData: v.photoData, vehicleClass: v.vehicleClass)
                .frame(maxWidth: .infinity)
                .frame(height: 136)
                .clipShape(RoundedRectangle(cornerRadius: 14))

            VStack(alignment: .leading, spacing: 4) {
                Text(v.displayName).font(.title3.bold())
                Text("ACTIVE VEHICLE")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1)
                    .foregroundStyle(Style.green)
            }

            Divider().overlay(.white.opacity(0.1))

            HStack {
                Spec(label: "Fuel type", value: v.fuelType.label)
                Spec(label: "Combined MPG", value: String(format: "%.1f MPG", v.mpg))
            }
            HStack {
                Spec(label: "Tank size", value: String(format: "%.1f gal", v.tankSizeGallons))
                Spec(label: "Full-tank range", value: String(format: "%.0f mi", v.fullTankRangeMiles))
            }
        }
        .padding(18)
        .background(Style.card, in: RoundedRectangle(cornerRadius: 20))
    }

    private var vehicleList: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("YOUR VEHICLES")
                .font(.caption.bold())
                .tracking(1)
                .foregroundStyle(Style.muted)
            ForEach(vehicles) { v in
                Button { editing = v } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(v.displayName).font(.subheadline.bold())
                            Text("\(v.fuelType.label) · \(v.mpg, specifier: "%.1f") MPG")
                                .font(.caption)
                                .foregroundStyle(Style.muted)
                        }
                        Spacer()
                        if v.isActive {
                            Text("Active").font(.caption.bold()).foregroundStyle(Style.green)
                        }
                    }
                    .padding(12)
                    .background(Style.card, in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Placeholder numbers carried over from the prototype. UC 13 (Track gas spending)
    /// will replace this with real data.
    private var spendCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("Monthly fuel spend").font(.headline)
                Text("About $42 less than last month.")
                    .font(.caption)
                    .foregroundStyle(Style.muted)
            }
            Spacer()
            Text("$186.42").font(.title3.bold()).foregroundStyle(Style.green)
        }
        .padding(16)
        .background(Style.card, in: RoundedRectangle(cornerRadius: 18))
    }

    private func actionLabel(_ title: String, _ icon: String) -> some View {
        Label(title, systemImage: icon)
            .font(.headline)
            .frame(maxWidth: .infinity)
            .padding(15)
            .background(Style.green, in: RoundedRectangle(cornerRadius: 14))
            .foregroundStyle(.black)
    }
}
