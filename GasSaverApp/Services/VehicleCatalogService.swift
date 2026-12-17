import Foundation
import GasSaverCore

/// Live vehicle trim and EPA fuel economy lookup. FuelEconomy.gov publishes
/// records for 1984–current model years; tank capacity is not in that dataset.
struct VehicleCatalogService {
    private let baseURL = URL(string: "https://www.fueleconomy.gov/ws/rest/vehicle")!

    struct MenuItem: Decodable, Identifiable, Hashable {
        let text: String
        let value: String
        var id: String { value }
    }

    struct EPAVehicle: Decodable {
        let id: String?
        let make: String?
        let model: String?
        let year: String?
        let comb08: String?
        let fuelType1: String?
        let VClass: String?
        let trany: String?
        let displ: String?
        let cylinders: String?

        enum CodingKeys: String, CodingKey {
            case id, make, model, year, comb08, fuelType1, VClass, trany, displ, cylinders
        }

        init(from decoder: Decoder) throws {
            let values = try decoder.container(keyedBy: CodingKeys.self)
            id = values.stringValue(forKey: .id)
            make = values.stringValue(forKey: .make)
            model = values.stringValue(forKey: .model)
            year = values.stringValue(forKey: .year)
            comb08 = values.stringValue(forKey: .comb08)
            fuelType1 = values.stringValue(forKey: .fuelType1)
            VClass = values.stringValue(forKey: .VClass)
            trany = values.stringValue(forKey: .trany)
            displ = values.stringValue(forKey: .displ)
            cylinders = values.stringValue(forKey: .cylinders)
        }

        var combinedMPG: Double? { Double(comb08 ?? "") }
        var fuel: FuelType {
            let name = (fuelType1 ?? "").lowercased()
            if name.contains("diesel") { return .diesel }
            if name.contains("premium") { return .premium }
            return .regular
        }
        var className: String? { VClass }
        var engineSummary: String? {
            var parts: [String] = []
            if let displ, !displ.isEmpty, displ != "0.0" { parts.append("\(displ)L") }
            if let cylinders, !cylinders.isEmpty, cylinders != "0" { parts.append("\(cylinders)-cyl") }
            if let trany, !trany.isEmpty { parts.append(trany) }
            return parts.isEmpty ? nil : parts.joined(separator: " · ")
        }
    }

    func years() async throws -> [Int] {
        try await menu(path: ["menu", "year"]).compactMap { Int($0.value) }.sorted(by: >)
    }

    func makes(year: Int) async throws -> [MenuItem] {
        try await menu(path: ["menu", "make"], query: ["year": String(year)])
    }

    func models(year: Int, make: String) async throws -> [MenuItem] {
        try await menu(path: ["menu", "model"], query: ["year": String(year), "make": make])
    }

    func trims(year: Int, make: String, model: String) async throws -> [MenuItem] {
        try await menu(path: ["menu", "options"], query: [
            "year": String(year), "make": make, "model": model
        ])
    }

    func vehicle(id: String) async throws -> EPAVehicle {
        let url = baseURL.appendingPathComponent(id)
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let (data, response) = try await URLSession.shared.data(for: request)
        try Self.check(response)
        if let record = try? JSONDecoder().decode(EPAVehicle.self, from: data),
           record.id != nil || record.comb08 != nil {
            return record
        }
        if let envelope = try? JSONDecoder().decode(VehicleEnvelope.self, from: data),
           let record = envelope.vehicle {
            return record
        }
        throw DecodingError.dataCorrupted(.init(codingPath: [], debugDescription: "Unexpected EPA vehicle response."))
    }

    private func menu(path: [String], query: [String: String] = [:]) async throws -> [MenuItem] {
        var url = path.reduce(baseURL) { $0.appendingPathComponent($1) }
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)!
        components.queryItems = (query.map { URLQueryItem(name: $0.key, value: $0.value) } +
                                 [URLQueryItem(name: "format", value: "json")])
        url = components.url!
        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        let (data, response) = try await URLSession.shared.data(for: request)
        try Self.check(response)
        if let envelope = try? JSONDecoder().decode(MenuEnvelope.self, from: data) {
            return envelope.menuItem
        }
        return try JSONDecoder().decode([MenuItem].self, from: data)
    }

    private static func check(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse,
              (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
    }
}

private struct MenuEnvelope: Decodable {
    let menuItem: [VehicleCatalogService.MenuItem]

    private enum CodingKeys: String, CodingKey { case menuItem }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        if let list = try? values.decode([VehicleCatalogService.MenuItem].self, forKey: .menuItem) {
            menuItem = list
        } else if let item = try? values.decode(VehicleCatalogService.MenuItem.self, forKey: .menuItem) {
            menuItem = [item]
        } else {
            menuItem = []
        }
    }
}

private struct VehicleEnvelope: Decodable {
    let vehicle: VehicleCatalogService.EPAVehicle?
}

private extension KeyedDecodingContainer where Key == VehicleCatalogService.EPAVehicle.CodingKeys {
    func stringValue(forKey key: Key) -> String? {
        if let value = try? decode(String.self, forKey: key) { return value }
        if let value = try? decode(Int.self, forKey: key) { return String(value) }
        if let value = try? decode(Double.self, forKey: key) { return String(value) }
        return nil
    }
}
