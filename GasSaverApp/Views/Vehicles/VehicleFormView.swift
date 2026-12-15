import SwiftUI
import SwiftData
import GasSaverCore

/// UC 3 Add or update a vehicle. Pass `vehicle: nil` to add, or a vehicle to edit.
/// Styled to match the prototype's dark theme. Saves to Supabase, then the local copy.
struct VehicleFormView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    let userId: String
    let vehicle: Vehicle?

    @State private var make = ""
    @State private var model = ""
    @State private var year = VehicleValidator.currentYear()
    @State private var fuelType: FuelType = .regular
    @State private var tankText = ""
    @State private var mpgText = ""
    @State private var makeActive = false
    @State private var errors: [VehicleField: String] = [:]
    @State private var isSaving = false
    @State private var saveFailed = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Vehicle") {
                    TextField("Make", text: $make)
                    errorText(.make)
                    TextField("Model", text: $model)
                    errorText(.model)
                    Picker("Year", selection: $year) {
                        ForEach(VehicleValidator.yearRange().reversed(), id: \.self) { y in
                            Text(String(y)).tag(y)
                        }
                    }
                    errorText(.year)
                }
                .listRowBackground(Style.card)

                Section("Fuel") {
                    Picker("Fuel type", selection: $fuelType) {
                        ForEach(FuelType.allCases) { Text($0.label).tag($0) }
                    }
                    errorText(.fuelType)
                    TextField("Tank size (gallons)", text: $tankText)
                        .keyboardType(.decimalPad)
                    errorText(.tankSize)
                    TextField("Combined MPG", text: $mpgText)
                        .keyboardType(.decimalPad)
                    errorText(.mpg)
                }
                .listRowBackground(Style.card)

                Section {
                    Toggle("Set as active vehicle", isOn: $makeActive)
                }
                .listRowBackground(Style.card)
            }
            .scrollContentBackground(.hidden)
            .background(Style.bg)
            .navigationTitle(vehicle == nil ? "Add Vehicle" : "Edit Vehicle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    if isSaving {
                        ProgressView()
                    } else {
                        Button("Save", action: save)
                    }
                }
            }
            .alert("Couldn't save", isPresented: $saveFailed) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Check your connection and try again. Your previous vehicle information was not changed.")
            }
            .onAppear(perform: load)
        }
        .tint(Style.green)
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private func errorText(_ field: VehicleField) -> some View {
        if let message = errors[field] {
            Text(message).font(.caption).foregroundStyle(.red)
        }
    }

    private func load() {
        guard let v = vehicle else { return }
        make = v.make
        model = v.model
        year = v.year
        fuelType = v.fuelType
        tankText = String(v.tankSizeGallons)
        mpgText = String(v.mpg)
        makeActive = v.isActive
    }

    private func save() {
        let input = VehicleInput(make: make, model: model, year: year,
                                 fuelType: fuelType,
                                 tankSize: Double(tankText), mpg: Double(mpgText),
                                 makeActive: makeActive)
        isSaving = true
        Task {
            defer { isSaving = false }
            do {
                try await VehicleService(context: context, userId: userId)
                    .save(input, editing: vehicle)
                dismiss()
            } catch VehicleError.invalid(let found) {
                errors = found                      // UC 3 extension 2a
            } catch {
                saveFailed = true
            }
        }
    }
}
