import SwiftUI
import SwiftData
import PhotosUI
import UIKit
import GasSaverCore

/// UC 3 Add or update a vehicle, with local vehicle pickers and a local photo.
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
    @State private var saveFailed = false
    @State private var saveErrorMessage = "The vehicle could not be saved."

    @State private var selectedMake = "Select a make"
    @State private var selectedModel = "Select a model"
    @State private var vehicleClass: String?
    @State private var epaVehicleId: String?

    @State private var photoData: Data?
    @State private var photoPickerItem: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            Form {
                VehiclePhotoSection(photoData: $photoData, photoPickerItem: $photoPickerItem,
                                    vehicleClass: vehicleClass)
                VehicleInfoSection(
                    year: $year,
                    make: $make,
                    model: $model,
                    selectedMake: $selectedMake,
                    selectedModel: $selectedModel,
                    fieldErrors: errors
                )

                VehicleFuelSection(fuelType: $fuelType, tankText: $tankText,
                                   mpgText: $mpgText, fieldErrors: errors)
                ActiveVehicleSection(isActive: $makeActive)
            }
            .scrollContentBackground(.hidden)
            .background(Style.bg)
            .navigationTitle(vehicle == nil ? "Add Vehicle" : "Edit Vehicle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save", action: save) }
            }
            .alert("Couldn't save", isPresented: $saveFailed) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(saveErrorMessage)
            }
            .task {
                load()
            }
        }
        .tint(Style.green)
        .preferredColorScheme(.dark)
    }

    private func load() {
        guard let v = vehicle else { return }
        make = v.make
        model = v.model
        selectedMake = VehicleOptions.makes.contains(v.make) ? v.make : "Other"
        let availableModels = VehicleOptions.models(for: v.make)
        selectedModel = availableModels.contains(v.model) ? v.model : "Other"
        year = v.year
        fuelType = v.fuelType
        tankText = String(v.tankSizeGallons)
        mpgText = String(v.mpg)
        makeActive = v.isActive
        photoData = v.photoData
        vehicleClass = v.vehicleClass
        epaVehicleId = v.epaVehicleId
    }

    @MainActor
    private func save() {
        let selectedMakeName = selectedMake == "Other"
            ? make : (selectedMake == "Select a make" ? "" : selectedMake)
        let selectedModelName = selectedModel == "Other"
            ? model : (selectedModel == "Select a model" ? "" : selectedModel)
        let input = VehicleInput(make: selectedMakeName, model: selectedModelName,
                                 year: year, fuelType: fuelType,
                                 tankSize: Double(tankText), mpg: Double(mpgText),
                                 makeActive: makeActive)
        Task {
            do {
                _ = try await VehicleService(context: context, userId: userId).save(
                    input, editing: vehicle, photoData: photoData,
                    vehicleClass: vehicleClass, epaVehicleId: epaVehicleId
                )
                dismiss()
            } catch VehicleError.invalid(let found) {
                errors = found
            } catch {
                saveErrorMessage = error.localizedDescription
                saveFailed = true
            }
        }
    }
}

private struct VehiclePhotoSection: View {
    @Binding var photoData: Data?
    @Binding var photoPickerItem: PhotosPickerItem?
    let vehicleClass: String?

    var body: some View {
        Section {
            HStack(spacing: 16) {
                VehicleArtwork(photoData: photoData, vehicleClass: vehicleClass)
                    .frame(width: 104, height: 76)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                VStack(alignment: .leading, spacing: 9) {
                    Text(photoData == nil ? "Default vehicle image" : "Your vehicle photo")
                        .font(.subheadline.weight(.semibold))
                    PhotosPicker(selection: $photoPickerItem, matching: .images) {
                        Label(photoData == nil ? "Choose a photo" : "Change photo",
                              systemImage: "photo")
                            .font(.caption.weight(.semibold))
                    }
                    if photoData != nil {
                        Button("Use default image", role: .destructive) {
                            photoData = nil
                        }
                        .font(.caption)
                    }
                }
            }
            .padding(.vertical, 4)
        } header: {
            Text("Vehicle photo")
        } footer: {
            Text("Your chosen photo is saved on this device. Without one, GasTracker shows a car illustration.")
        }
        .listRowBackground(Style.card)
        .onChange(of: photoPickerItem) { _, item in
            guard let item else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    photoData = data
                }
            }
        }
    }
}

private struct VehicleFuelSection: View {
    @Binding var fuelType: FuelType
    @Binding var tankText: String
    @Binding var mpgText: String
    let fieldErrors: [VehicleField: String]

    var body: some View {
        Section {
            Picker("Fuel type", selection: $fuelType) {
                ForEach(FuelType.allCases) { fuel in
                    Text(fuel.label).tag(fuel)
                }
            }
            errorLabel(fieldErrors[.fuelType])
            TextField("Tank size (gallons)", text: $tankText)
                .keyboardType(.decimalPad)
            errorLabel(fieldErrors[.tankSize])
            TextField("Combined MPG", text: $mpgText)
                .keyboardType(.decimalPad)
            errorLabel(fieldErrors[.mpg])
        } header: {
            Text("Fuel and range")
        } footer: {
            Text("Enter the combined MPG and tank capacity from your owner's manual or vehicle specifications.")
        }
        .listRowBackground(Style.card)
    }

    @ViewBuilder
    private func errorLabel(_ message: String?) -> some View {
        if let message {
            Text(message).font(.caption).foregroundStyle(.red)
        }
    }
}

private struct ActiveVehicleSection: View {
    @Binding var isActive: Bool

    var body: some View {
        Section {
            Toggle("Set as active vehicle", isOn: $isActive)
        }
        .listRowBackground(Style.card)
    }
}

private struct VehicleInfoSection: View {
    @Binding var year: Int
    @Binding var make: String
    @Binding var model: String
    @Binding var selectedMake: String
    @Binding var selectedModel: String
    let fieldErrors: [VehicleField: String]

    private var modelChoices: [String] {
        guard selectedMake != "Select a make" else { return ["Select a model", "Other"] }
        return VehicleOptions.models(for: selectedMake == "Other" ? make : selectedMake)
    }

    private var makeSelection: Binding<String> {
        Binding(
            get: { selectedMake },
            set: { value in
                selectedMake = value
                if value == "Select a make" {
                    make = ""
                    selectedModel = "Select a model"
                    model = ""
                } else if value != "Other" {
                    make = value
                    let firstModel = VehicleOptions.models(for: value).first ?? "Other"
                    selectedModel = firstModel
                    model = firstModel == "Other" ? "" : firstModel
                } else {
                    make = ""
                    selectedModel = "Other"
                    model = ""
                }
            }
        )
    }

    private var modelSelection: Binding<String> {
        Binding(
            get: { selectedModel },
            set: { value in
                selectedModel = value
                model = (value == "Other" || value == "Select a model") ? "" : value
            }
        )
    }

    var body: some View {
        Section {
            Picker("Year", selection: $year) {
                ForEach(Array(VehicleValidator.yearRange().reversed()), id: \.self) { year in
                    Text(String(year)).tag(year)
                }
            }
            .pickerStyle(.menu)
            errorLabel(fieldErrors[.year])

            Picker("Make", selection: makeSelection) {
                ForEach(VehicleOptions.makes, id: \.self) { value in
                    Text(value).tag(value)
                }
            }
            .pickerStyle(.menu)
            if selectedMake == "Other" {
                TextField("Make", text: $make)
            }
            errorLabel(fieldErrors[.make])

            Picker("Model", selection: modelSelection) {
                ForEach(modelChoices, id: \.self) { value in
                    Text(value).tag(value)
                }
            }
            .pickerStyle(.menu)
            .disabled(selectedMake == "Select a make")
            if selectedModel == "Other" {
                TextField("Model", text: $model)
            }
            errorLabel(fieldErrors[.model])
        } header: {
            Text("Find your vehicle")
        } footer: {
            Text("Choose from the built-in vehicle lists. Fuel type, tank size, and MPG can be adjusted below. Select Other to enter a make or model that is not listed.")
        }
        .listRowBackground(Style.card)
    }

    @ViewBuilder
    private func errorLabel(_ message: String?) -> some View {
        if let message {
            Text(message).font(.caption).foregroundStyle(.red)
        }
    }
}

private enum VehicleOptions {
    static let makes = [
        "Select a make", "Acura", "Alfa Romeo", "Audi", "BMW", "Buick", "Cadillac", "Chevrolet",
        "Chrysler", "Dodge", "Fiat", "Ford", "Genesis", "GMC", "Honda", "Hyundai",
        "Infiniti", "Jaguar", "Jeep", "Kia", "Land Rover", "Lexus", "Lincoln", "Mazda",
        "Mercedes-Benz", "Mini", "Mitsubishi", "Nissan", "Polestar", "Porsche", "Ram",
        "Rivian", "Subaru", "Tesla", "Toyota", "Volkswagen", "Volvo", "Other"
    ]

    private static let modelsByMake: [String: [String]] = [
        "Acura": ["ADX", "Integra", "MDX", "RDX", "TLX", "ZDX"],
        "Alfa Romeo": ["Giulia", "Stelvio", "Tonale"],
        "Audi": ["A3", "A4", "A5", "A6", "A7", "A8", "Q3", "Q4 e-tron", "Q5", "Q7", "Q8", "e-tron GT"],
        "BMW": ["2 Series", "3 Series", "4 Series", "5 Series", "7 Series", "X1", "X3", "X5", "X7", "i4", "i5", "i7", "iX"],
        "Buick": ["Enclave", "Encore GX", "Envision", "Envista"],
        "Cadillac": ["CT4", "CT5", "Escalade", "Lyriq", "Optiq", "XT4", "XT5", "XT6"],
        "Chevrolet": ["Blazer", "Bolt", "Camaro", "Colorado", "Corvette", "Equinox", "Malibu", "Silverado", "Suburban", "Tahoe", "Trailblazer", "Traverse", "Trax"],
        "Chrysler": ["300", "Pacifica", "Voyager"],
        "Dodge": ["Challenger", "Charger", "Durango", "Hornet"],
        "Fiat": ["500e"],
        "Ford": ["Bronco", "Bronco Sport", "E-Transit", "Escape", "Expedition", "Explorer", "F-150", "Maverick", "Mustang", "Mustang Mach-E", "Ranger", "Transit"],
        "Genesis": ["G70", "G80", "G90", "GV60", "GV70", "GV80"],
        "GMC": ["Acadia", "Canyon", "Hummer EV", "Sierra", "Terrain", "Yukon"],
        "Honda": ["Accord", "Civic", "CR-V", "HR-V", "Odyssey", "Passport", "Pilot", "Prologue", "Ridgeline"],
        "Hyundai": ["Elantra", "Ioniq 5", "Ioniq 6", "Kona", "Palisade", "Santa Cruz", "Santa Fe", "Sonata", "Tucson", "Venue"],
        "Infiniti": ["QX50", "QX55", "QX60", "QX80"],
        "Jaguar": ["E-PACE", "F-PACE", "F-TYPE", "I-PACE", "XE", "XF"],
        "Jeep": ["Cherokee", "Compass", "Gladiator", "Grand Cherokee", "Grand Wagoneer", "Renegade", "Wagoneer", "Wrangler"],
        "Kia": ["Carnival", "EV6", "EV9", "Forte", "K4", "K5", "Niro", "Seltos", "Sorento", "Soul", "Sportage", "Telluride"],
        "Land Rover": ["Defender", "Discovery", "Discovery Sport", "Range Rover", "Range Rover Evoque", "Range Rover Sport", "Range Rover Velar"],
        "Lexus": ["ES", "GX", "IS", "LC", "LS", "LX", "NX", "RC", "RX", "RZ", "TX", "UX"],
        "Lincoln": ["Aviator", "Corsair", "Nautilus", "Navigator"],
        "Mazda": ["CX-30", "CX-5", "CX-50", "CX-70", "CX-90", "Mazda3", "Mazda6", "MX-5 Miata", "MX-30"],
        "Mercedes-Benz": ["A-Class", "C-Class", "E-Class", "EQS", "EQE", "GLA", "GLB", "GLC", "GLE", "GLS", "S-Class"],
        "Mini": ["Clubman", "Countryman", "Hardtop", "Cooper"],
        "Mitsubishi": ["Eclipse Cross", "Mirage", "Outlander", "Outlander Sport"],
        "Nissan": ["Altima", "Ariya", "Armada", "Frontier", "Kicks", "LEAF", "Murano", "Pathfinder", "Rogue", "Sentra", "Titan", "Versa", "Z"],
        "Polestar": ["Polestar 2", "Polestar 3", "Polestar 4"],
        "Porsche": ["718 Boxster", "718 Cayman", "911", "Cayenne", "Macan", "Panamera", "Taycan"],
        "Ram": ["1500", "2500", "3500", "ProMaster"],
        "Rivian": ["R1S", "R1T", "EDV"],
        "Subaru": ["Ascent", "BRZ", "Crosstrek", "Forester", "Impreza", "Legacy", "Outback", "Solterra", "WRX"],
        "Tesla": ["Model 3", "Model S", "Model X", "Model Y", "Cybertruck"],
        "Toyota": ["4Runner", "Camry", "Corolla", "Crown", "Grand Highlander", "Highlander", "Land Cruiser", "Prius", "RAV4", "Sequoia", "Sienna", "Tacoma", "Tundra"],
        "Volkswagen": ["Atlas", "Atlas Cross Sport", "Golf", "ID.4", "Jetta", "Taos", "Tiguan"],
        "Volvo": ["S60", "S90", "V60", "XC40", "XC60", "XC90", "EX30", "EX90"]
    ]

    static func models(for make: String) -> [String] {
        (modelsByMake[make] ?? []) + ["Other"]
    }
}

struct VehicleArtwork: View {
    let photoData: Data?
    let vehicleClass: String?

    var body: some View {
        Group {
            if let photoData, let image = UIImage(data: photoData) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    LinearGradient(colors: [Style.green.opacity(0.22), Style.card],
                                   startPoint: .topLeading, endPoint: .bottomTrailing)
                    Image(systemName: symbol)
                        .font(.system(size: 42, weight: .medium))
                        .foregroundStyle(Style.green)
                }
            }
        }
        .accessibilityLabel(photoData == nil ? "Default vehicle illustration" : "Selected vehicle photo")
    }

    private var symbol: String {
        let category = (vehicleClass ?? "").lowercased()
        if category.contains("pickup") || category.contains("truck") { return "truck.box.fill" }
        if category.contains("van") { return "bus.fill" }
        return "car.side.fill"
    }
}
