import SwiftUI
import SwiftData
import GasSaverCore

struct TrackDemoView: View {
    @Environment(SessionStore.self) private var session
    @Query(sort: \Vehicle.createdAt) private var allVehicles: [Vehicle]

    @State private var gallonsInput: String = "10"
    @State private var pricePerGallonInput: String = "4.50"
    @State private var tripMilesInput: String = "120"

    private var activeVehicle: Vehicle? {
        allVehicles.first { $0.userId == session.userId && $0.isActive }
    }

    private var gallons: Double { Double(gallonsInput) ?? 0 }
    private var pricePerGallon: Double { Double(pricePerGallonInput) ?? 0 }
    private var tripMiles: Double { Double(tripMilesInput) ?? 0 }

    var body: some View {
        NavigationStack {
            Form {
                Section("Active Vehicle") {
                    if let vehicle = activeVehicle {
                        LabeledContent("Vehicle", value: vehicle.displayName)
                        LabeledContent("Fuel", value: vehicle.fuelType.label)
                        LabeledContent("Rated MPG", value: String(format: "%.1f", vehicle.mpg))
                        LabeledContent("Full-Tank Range", value: String(format: "%.0f mi", vehicle.fullTankRangeMiles))
                    } else {
                        Text("No active vehicle yet. Add or select one in the Vehicles tab.")
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Fill-Up Calculator") {
                    TextField("Gallons", text: $gallonsInput)
                        .keyboardType(.decimalPad)
                    TextField("Price per Gallon ($)", text: $pricePerGallonInput)
                        .keyboardType(.decimalPad)

                    let totalCost = FuelMath.fillUpCost(gallons: gallons, pricePerGallon: pricePerGallon)
                    LabeledContent("Estimated Fill-Up Cost", value: totalCost.formatted(.currency(code: "USD")))

                    if let vehicle = activeVehicle {
                        let addedRange = FuelMath.range(mpg: vehicle.mpg, gallons: gallons)
                        LabeledContent("Range Added", value: String(format: "%.0f mi", addedRange))
                    }
                }

                if let vehicle = activeVehicle {
                    Section("Trip Estimate") {
                        TextField("Trip Distance (miles)", text: $tripMilesInput)
                            .keyboardType(.decimalPad)

                        if let neededGallons = FuelMath.gallonsNeeded(miles: tripMiles, mpg: vehicle.mpg) {
                            LabeledContent("Gallons Needed", value: String(format: "%.2f gal", neededGallons))
                        }
                        if let cost = FuelMath.tripCost(miles: tripMiles, mpg: vehicle.mpg, pricePerGallon: pricePerGallon) {
                            LabeledContent("Estimated Trip Cost", value: cost.formatted(.currency(code: "USD")))
                        }
                        if let perMile = FuelMath.costPerMile(mpg: vehicle.mpg, pricePerGallon: pricePerGallon) {
                            LabeledContent("Cost per Mile", value: perMile.formatted(.currency(code: "USD")))
                        }
                    }
                }
            }
            .navigationTitle("Track")
        }
    }
}